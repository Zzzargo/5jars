package com.zargo.fivejars.spring_server.cobol_bridge;

import com.zargo.fivejars.spring_server.common.exceptions.BusinessLogicException;
import com.zargo.fivejars.spring_server.common.exceptions.CobolExecutionException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.SmartLifecycle;
import org.springframework.stereotype.Component;

import java.lang.foreign.*;
import java.lang.invoke.MethodHandle;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

@Component
@Slf4j
public class CobolEngine implements SmartLifecycle {
    private static final String KERNEL_LIB_NAME = "fivejars_cobol_kernel";

    // All COBOL PICs used for money are S9(13)V99 =>
    //      15 digits + 1 sign = 16 / 2 = 8 bytes for a number in COMP-3 format
    private static final int COMP3_NUMS_DIGITS = 15;
    private static final int COMP3_NUMS_DECIMALS = 2;
    private static final int COMP3_NUMS_BYTELEN = (COMP3_NUMS_DIGITS + 1) / 2;

    // Coefficients are S9(1)V9(4) => 5 digits + 1 sign = 6 / 2 = 3 bytes
    private static final int COEFFICIENT_DIGITS = 5;
    private static final int COEFFICIENT_DECIMALS = 4;
    private static final int COEFFICIENT_BYTELEN = (COEFFICIENT_DIGITS + 1) / 2;

    // Where the fields of a LK-JAR start in DISTRIBUTE. COBOL puts them one after another, without padding
    private static final long JAR_COEFFICIENT_OFFSET = COMP3_NUMS_BYTELEN;
    private static final long JAR_SHARE_OFFSET = JAR_COEFFICIENT_OFFSET + COEFFICIENT_BYTELEN;
    private static final long JAR_NEW_BALANCE_OFFSET = JAR_SHARE_OFFSET + COMP3_NUMS_BYTELEN;
    private static final long JAR_BYTELEN = JAR_NEW_BALANCE_OFFSET + COMP3_NUMS_BYTELEN;

    // The standard signals are numbered 1-31 on both Linux and macOS
    private static final int MAX_SIGNAL = 31;
    // Intentionally bigger than the C struct sigaction, whose size depends on the OS
    private static final int SIGACTION_BYTELEN = 256;

    private final MethodHandle testStringHandle;
    private final MethodHandle depositHandle;
    private final MethodHandle withdrawHandle;
    private final MethodHandle distributeHandle;

    // -----------------------------------------------------------------------------------------------------------------
    // Lifecycle: because the COBOL engine calls cob_stop_run() which can ultimately stop the JVM
    // Gotta make sure the engine is deconstructed dead last
    private boolean isRunning = false;
    private final MethodHandle cleanupHandle;

    public CobolEngine(@Value("${app.cobol.kernel-dir}") String cobolKernelDir) {
        final Linker linker = Linker.nativeLinker();

        this.loadKernel(cobolKernelDir);

        // A loader lookup works only with the libraries that were loaded prior to the lookup's creation
        final SymbolLookup loadedLibrariesLookup = SymbolLookup.loaderLookup();

        this.initCobolRuntime(linker, loadedLibrariesLookup);

        // To successfully destroy the CobolEngine instance the launched COBOL runtime needs to be cleaned up
        // void cob_stop_run(int ret_code) exits the program
        // int cob_tidy() only deallocates resources set up by the runtime
        // Don't know why but cob_tidy just keeps throwing segfaults at me while cob_stop_run is kind, so I choose that
        final MemorySegment cleanupMemorySegment = loadedLibrariesLookup.find("cob_stop_run").orElseThrow();
        final FunctionDescriptor cleanupDescriptor = FunctionDescriptor.ofVoid(ValueLayout.JAVA_INT);
        this.cleanupHandle = linker.downcallHandle(cleanupMemorySegment, cleanupDescriptor);

        // All the programs for money take 3 parameters. The returned int is COBOL's RETURN-CODE
        final FunctionDescriptor mathProgramDescriptor = FunctionDescriptor.of(
                ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS, ValueLayout.ADDRESS
        );

        this.depositHandle = linker.downcallHandle(
                loadedLibrariesLookup.find("DEPOSIT").orElseThrow(),
                mathProgramDescriptor
        );

        this.withdrawHandle = linker.downcallHandle(
                loadedLibrariesLookup.find("WITHDRAW").orElseThrow(),
                mathProgramDescriptor
        );

        this.distributeHandle = linker.downcallHandle(
                loadedLibrariesLookup.find("DISTRIBUTE").orElseThrow(),
                mathProgramDescriptor
        );

        this.testStringHandle = linker.downcallHandle(
                loadedLibrariesLookup.find("COBOL__TEST").orElseThrow(),
                FunctionDescriptor.ofVoid((ValueLayout.ADDRESS))
        );
    }

    /**
     * Initializes the COBOL runtime without letting it keep the signal handlers it installs.
     * The JVM needs its own ones (e.g. it recovers from some SIGSEGVs), while those of libcob just end the process.
     */
    private void initCobolRuntime(final Linker linker, final SymbolLookup cobolLookup) {
        // void cob_init(const int, char **)
        final MethodHandle initHandle = linker.downcallHandle(
                cobolLookup.find("cob_init").orElseThrow(),
                FunctionDescriptor.ofVoid(ValueLayout.JAVA_INT, ValueLayout.ADDRESS)
        );
        // int sigaction(int signal, const struct sigaction *new, struct sigaction *old). Returns 0 on success
        final MethodHandle sigactionHandle = linker.downcallHandle(
                linker.defaultLookup().find("sigaction").orElseThrow(),
                FunctionDescriptor.of(
                        ValueLayout.JAVA_INT, ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS
                )
        );

        try (Arena arena = Arena.ofConfined()) {
            // Save the JVM's handlers. The index is the signal number
            final MemorySegment[] jvmHandlers = new MemorySegment[MAX_SIGNAL + 1];
            for (int signal = 1; signal <= MAX_SIGNAL; signal++) {
                final MemorySegment handler = arena.allocate(SIGACTION_BYTELEN, 16);
                final int status = (int) sigactionHandle.invokeExact(signal, MemorySegment.NULL, handler);
                if (status == 0) {
                    jvmHandlers[signal] = handler;
                }
            }

            initHandle.invokeExact(0, MemorySegment.NULL);

            // Put them back
            for (int signal = 1; signal <= MAX_SIGNAL; signal++) {
                if (jvmHandlers[signal] != null) {
                    // The status is ignored because the OS never allows changing SIGKILL and SIGSTOP
                    final int _ = (int) sigactionHandle.invokeExact(signal, jvmHandlers[signal], MemorySegment.NULL);
                }
            }
        } catch (Throwable e) {
            throw new IllegalStateException("Couldn't initialize the COBOL runtime", e);
        }
    }

    private void loadKernel(final String configuredDir) {
        String kernelDir = configuredDir;

        if (kernelDir == null || kernelDir.isBlank()) {
            log.warn("COBOL kernel directory was not injected via app config. Searching for env var...");
            kernelDir = System.getenv("COBOL_KERNEL_DIR");
        }
        if (kernelDir == null || kernelDir.isBlank()) {
            throw new IllegalStateException("COBOL kernel directory not found in the app config or env vars");
        }

        // The file name depends on the OS: lib<name>.so on Linux, lib<name>.dylib on macOS
        final Path kernelPath = Path.of(kernelDir)
                .resolve(System.mapLibraryName(KERNEL_LIB_NAME))
                .toAbsolutePath()
                .normalize();
        if (!Files.exists(kernelPath)) {
            throw new IllegalStateException("COBOL kernel library at " + kernelPath + " doesn't exist");
        }

        // The kernel is linked against libcob, so the OS loads the COBOL runtime along with it
        System.load(kernelPath.toString());
        log.info("COBOL kernel library loaded from {}", kernelPath);
    }

    @Override
    public void start() {
        this.isRunning = true;
    }

    @Override
    public void stop() {
        if (this.isRunning) {
            this.isRunning = false;
            try {
                this.cleanupHandle.invokeExact(0);
            } catch (Throwable e) {
                // Could ignore that but it can be useful
                System.out.println("Error calling \"cob_stop_run\": " + e.getMessage());
            }
        }
    }

    @Override
    public boolean isRunning() {
        return this.isRunning;
    }

    @Override
    public int getPhase() {
        // Integer.MIN_VALUE ensures this bean is stopped LAST during context shutdown
        return Integer.MIN_VALUE;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // COBOL calls
    // libcob can't handle simultaneous calls: they corrupt each other's results or crash the JVM. Any method that calls
    // COBOL must be synchronized, so that only one of them runs at a time

    public synchronized BigDecimal deposit(final BigDecimal balance, final BigDecimal amount) throws RuntimeException {
        return this.calculateBalance(depositHandle, balance, amount);
    }

    /// Only subtracts: checking that there is enough money is up to the caller
    public synchronized BigDecimal withdraw(final BigDecimal balance, final BigDecimal amount) throws RuntimeException {
        return this.calculateBalance(withdrawHandle, balance, amount);
    }

    /// Calls a program that takes the current balance and an amount, and writes the new balance to its third parameter.
    /// The program returns 0, or 1 if the new balance has too many digits
    private BigDecimal calculateBalance(
            final MethodHandle programHandle, final BigDecimal balance, final BigDecimal amount
    ) {
        if (balance == null || amount == null) {
            throw new NullPointerException("Balance or amount is null");
        }
        final int returnCode;
        final BigDecimal newBalance;

        try (Arena arena = Arena.ofConfined()) {
            MemorySegment balanceSeg = arena.allocateFrom(ValueLayout.JAVA_BYTE, moneyToComp3(balance));
            MemorySegment amountSeg = arena.allocateFrom(ValueLayout.JAVA_BYTE, moneyToComp3(amount));
            MemorySegment resultSeg = arena.allocate(COMP3_NUMS_BYTELEN);

            returnCode = (int) programHandle.invokeExact(balanceSeg, amountSeg, resultSeg);
            newBalance = readMoney(resultSeg, 0);
        } catch (Throwable e) {
            throw new CobolExecutionException(e.getMessage());
        }

        checkReturnCode(returnCode);
        return newBalance;
    }

    /**
     * Splits an income across jars by coefficient. The shares always add up to the income: they are rounded down to
     * whole cents and the jar with the biggest coefficient gets the leftover ones.
     * Checking that the coefficients sum to 1 is up to the caller.
     * @param balances the current balances of the jars
     * @param coefficients the coefficients of the same jars, in the same order
     * @return the results, in the same order
     */
    public synchronized List<IncomeShare> distribute(
            final BigDecimal income, final List<BigDecimal> balances, final List<BigDecimal> coefficients
    ) {
        final int jarCount = balances.size();
        if (jarCount == 0 || jarCount != coefficients.size()) {
            throw new IllegalArgumentException("Each jar needs a balance and a coefficient, and there must be a jar");
        }
        final int returnCode;
        final List<IncomeShare> shares = new ArrayList<>(jarCount);

        try (Arena arena = Arena.ofConfined()) {
            MemorySegment incomeSeg = arena.allocateFrom(ValueLayout.JAVA_BYTE, moneyToComp3(income));
            MemorySegment jarCountSeg = arena.allocateFrom(ValueLayout.JAVA_INT, jarCount);
            MemorySegment jarsSeg = arena.allocate(JAR_BYTELEN * jarCount);

            for (int i = 0; i < jarCount; i++) {
                final long jarOffset = i * JAR_BYTELEN;
                final byte[] coefficient = CobolConverter.decimalToComp3(
                        coefficients.get(i), COEFFICIENT_DIGITS, COEFFICIENT_DECIMALS
                );
                writeBytes(jarsSeg, jarOffset, moneyToComp3(balances.get(i)));
                writeBytes(jarsSeg, jarOffset + JAR_COEFFICIENT_OFFSET, coefficient);
            }

            returnCode = (int) distributeHandle.invokeExact(incomeSeg, jarCountSeg, jarsSeg);

            // The results are unusable if the program failed
            for (int i = 0; returnCode == 0 && i < jarCount; i++) {
                final long jarOffset = i * JAR_BYTELEN;
                shares.add(new IncomeShare(
                        readMoney(jarsSeg, jarOffset + JAR_SHARE_OFFSET),
                        readMoney(jarsSeg, jarOffset + JAR_NEW_BALANCE_OFFSET)
                ));
            }
        } catch (Throwable e) {
            throw new CobolExecutionException(e.getMessage());
        }

        checkReturnCode(returnCode);
        return shares;
    }

    private static void checkReturnCode(final int returnCode) {
        if (returnCode != 0) {
            throw new BusinessLogicException("A jar can't hold more than 9,999,999,999,999.99");
        }
    }

    private static byte[] moneyToComp3(final BigDecimal value) {
        return CobolConverter.decimalToComp3(value, COMP3_NUMS_DIGITS, COMP3_NUMS_DECIMALS);
    }

    private static BigDecimal readMoney(final MemorySegment segment, final long offset) {
        return CobolConverter.comp3ToDecimal(
                segment.asSlice(offset, COMP3_NUMS_BYTELEN).toArray(ValueLayout.JAVA_BYTE), COMP3_NUMS_DECIMALS
        );
    }

    private static void writeBytes(final MemorySegment segment, final long offset, final byte[] bytes) {
        MemorySegment.copy(bytes, 0, segment, ValueLayout.JAVA_BYTE, offset, bytes.length);
    }

    public synchronized String checkString() {
        try (Arena arena = Arena.ofConfined()) {
            // A non null-terminated string of max 20 alphanumerics
            MemorySegment resultSeg = arena.allocateFrom(ValueLayout.JAVA_BYTE, new byte[20]);
            testStringHandle.invokeExact(resultSeg);
            var cStyleString = resultSeg.toArray(ValueLayout.JAVA_BYTE);
            return new String(cStyleString).trim();
        } catch (Throwable e) {
            throw new CobolExecutionException(e.getMessage());
        }
    }
}
