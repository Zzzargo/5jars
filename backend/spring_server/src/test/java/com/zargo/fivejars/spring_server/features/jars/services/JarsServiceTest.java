package com.zargo.fivejars.spring_server.features.jars.services;

import com.zargo.fivejars.spring_server.cobol_bridge.CobolEngine;
import com.zargo.fivejars.spring_server.common.exceptions.BusinessLogicException;
import com.zargo.fivejars.spring_server.common.exceptions.ResourceNotFoundException;
import com.zargo.fivejars.spring_server.features.audit.models.AuditAction;
import com.zargo.fivejars.spring_server.features.audit.services.AuditService;
import com.zargo.fivejars.spring_server.features.jars.dtos.JarRequest;
import com.zargo.fivejars.spring_server.features.jars.dtos.MoneyOpRequest;
import com.zargo.fivejars.spring_server.features.jars.dtos.TransferRequest;
import com.zargo.fivejars.spring_server.features.jars.models.Jar;
import com.zargo.fivejars.spring_server.features.jars.models.JarColor;
import com.zargo.fivejars.spring_server.features.jars.repository.JarsRepository;
import com.zargo.fivejars.spring_server.features.transactions.models.Transaction;
import com.zargo.fivejars.spring_server.features.transactions.models.TransactionType;
import com.zargo.fivejars.spring_server.features.transactions.repository.TransactionsRepository;
import com.zargo.fivejars.spring_server.features.users.models.User;
import com.zargo.fivejars.spring_server.features.users.repository.UserRepository;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("Jars Service Test: Business Logic")
public class JarsServiceTest {
    @Mock
    private JarsRepository jarsRepository;
    @Mock
    private TransactionsRepository transactionsRepository;
    @Mock
    private UserRepository userRepository;
    @Mock
    private AuditService auditService;

    private CobolEngine cobolEngine;
    private JarsService jarsService;

    private User testUser;
    private UUID testJarId;
    private Jar testJar;

    @BeforeEach
    void setUp() {
        this.cobolEngine = new CobolEngine("");
        this.jarsService = new JarsService(
                jarsRepository, transactionsRepository, userRepository, auditService, cobolEngine
        );

        this.testUser = User.builder().id(UUID.randomUUID()).username("alex").build();
        this.testJarId = UUID.randomUUID();
        this.testJar = Jar.builder()
                .id(testJarId)
                .name("Savings")
                .balance(new BigDecimal("200.00"))
                .coefficient(new BigDecimal("0.50"))
                .color(JarColor.VIOLET)
                .owner(testUser)
                .build();
    }

    @Nested
    @DisplayName("Jar Creation")
    class CreateJarTests {
        // The existing test jar already takes 50%

        @Test
        @DisplayName("Create: Should count the new jar towards the 100% limit")
        void createShouldRejectCoefficientsOverOne() {
            when(jarsRepository.findAllByOwnerIdAndDeletedAtIsNull(testUser.getId())).thenReturn(List.of(testJar));
            JarRequest request = new JarRequest("Fun", null, new BigDecimal("0.5001"), null);

            assertThrows(BusinessLogicException.class, () -> jarsService.createJar(request, testUser));

            verify(jarsRepository, never()).save(any());
        }

        @Test
        @DisplayName("Create: Should allow reaching exactly 100%")
        void createShouldAllowExactlyOne() {
            when(jarsRepository.findAllByOwnerIdAndDeletedAtIsNull(testUser.getId())).thenReturn(List.of(testJar));
            when(jarsRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));
            JarRequest request = new JarRequest("Fun", null, new BigDecimal("0.5"), null);

            assertEquals("Fun", jarsService.createJar(request, testUser).getName());
            verify(auditService).record(eq(testUser.getId()), eq(AuditAction.JAR_CREATED), any(), isNull(), notNull());
        }

        @ParameterizedTest(name = "Create: With {0} taken and {1} chosen, the color should be {2}")
        @CsvSource({
                "VIOLET,                                            ,     CORAL",
                "CORAL SKY,                                         ,     VIOLET",  // Freed by a deleted jar
                "VIOLET CORAL SKY PINK TEAL SLATE ORCHID CLAY,      ,     VIOLET",
                "VIOLET VIOLET CORAL SKY PINK TEAL SLATE ORCHID CLAY,,    CORAL",
                "VIOLET,                                            CLAY, CLAY",
                "VIOLET,                                            VIOLET, VIOLET",  // Two jars can share a color
        })
        void createShouldSetTheColor(String taken, JarColor chosen, JarColor expected) {
            List<Jar> jars = Arrays.stream(taken.split(" "))
                    .map(color -> Jar.builder().coefficient(BigDecimal.ZERO).color(JarColor.valueOf(color)).build())
                    .toList();
            when(jarsRepository.findAllByOwnerIdAndDeletedAtIsNull(testUser.getId())).thenReturn(jars);
            when(jarsRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));
            JarRequest request = new JarRequest("Fun", null, BigDecimal.ZERO, chosen);

            assertEquals(expected, jarsService.createJar(request, testUser).getColor());
        }
    }

    @Nested
    @DisplayName("Jar Editing")
    class UpdateJarTests {
        // The test jar takes 50%, the other one is set by each test
        private void mockJars(String otherCoefficient) {
            Jar other = Jar.builder().id(UUID.randomUUID()).coefficient(new BigDecimal(otherCoefficient)).build();
            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(testJarId, testUser.getId()))
                    .thenReturn(Optional.of(testJar));
            when(jarsRepository.findAllByOwnerIdAndDeletedAtIsNull(testUser.getId())).thenReturn(List.of(testJar, other));
        }

        @ParameterizedTest(name = "Update: 0.50 -> {1} next to {0} should be allowed")
        @CsvSource({
                "0.40, 0.60",  // Reaches exactly 100%
                "0.40, 0.10",
                "0.51, 0.50",  // Already over 100%, unchanged
                "0.70, 0.40",  // Already over 100%, lowered but still over
        })
        void updateShouldChangeTheJar(String otherCoefficient, BigDecimal newCoefficient) {
            mockJars(otherCoefficient);
            when(jarsRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

            Jar result = jarsService.updateJar(testJarId, testUser, new JarRequest("Trips", "Sea", newCoefficient, JarColor.SKY));

            assertEquals("Trips", result.getName());
            assertEquals("Sea", result.getDescription());
            assertEquals(newCoefficient, result.getCoefficient());
            assertEquals(new BigDecimal("200.00"), result.getBalance());

            Map<String, Object> before = new HashMap<>();
            before.put("name", "Savings");
            before.put("description", null);
            before.put("coefficient", new BigDecimal("0.50"));
            before.put("color", JarColor.VIOLET);
            Map<String, Object> after = Map.of(
                    "name", "Trips", "description", "Sea", "coefficient", newCoefficient, "color", JarColor.SKY
            );
            verify(auditService).record(testUser.getId(), AuditAction.JAR_UPDATED, testJarId, before, after);
        }

        @Test
        @DisplayName("Update: Should keep the color when none is sent")
        void updateShouldKeepTheColor() {
            mockJars("0.10");
            when(jarsRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));
            JarRequest request = new JarRequest("Trips", null, new BigDecimal("0.50"), null);

            assertEquals(JarColor.VIOLET, jarsService.updateJar(testJarId, testUser, request).getColor());
        }

        @Test
        @DisplayName("Update: Should reject raising the total over 100%")
        void updateShouldRejectCoefficientsOverOne() {
            mockJars("0.40");
            JarRequest request = new JarRequest("Trips", null, new BigDecimal("0.6001"), null);

            assertThrows(BusinessLogicException.class, () -> jarsService.updateJar(testJarId, testUser, request));

            assertEquals("Savings", testJar.getName());
            verify(jarsRepository, never()).save(any());
            verifyNoInteractions(auditService);
        }

        @Test
        @DisplayName("Update: Jar not found or wrong owner (BOLA) must throw ResourceNotFoundException")
        void updateShouldThrowWhenJarNotFoundOrWrongOwner() {
            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(testJarId, testUser.getId())).thenReturn(Optional.empty());
            JarRequest request = new JarRequest("Trips", null, BigDecimal.ZERO, null);

            assertThrows(ResourceNotFoundException.class, () -> jarsService.updateJar(testJarId, testUser, request));

            verify(jarsRepository, never()).save(any());
        }
    }

    @Nested
    @DisplayName("Jar Deletion")
    class DeleteJarTests {
        @Test
        @DisplayName("Delete: Should hide an empty jar without erasing it")
        void deleteShouldHideEmptyJar() {
            testJar.setBalance(new BigDecimal("0.00"));
            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(testJarId, testUser.getId()))
                    .thenReturn(Optional.of(testJar));

            jarsService.deleteJar(testJarId, testUser);

            assertNotNull(testJar.getDeletedAt());
            verify(jarsRepository).save(testJar);
            verify(jarsRepository, never()).delete(any());
            verify(auditService).record(eq(testUser.getId()), eq(AuditAction.JAR_DELETED), eq(testJarId), notNull(), isNull());
        }

        @Test
        @DisplayName("Delete: Should reject a jar that still has money")
        void deleteShouldRejectJarWithMoney() {
            testJar.setBalance(new BigDecimal("0.01"));
            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(testJarId, testUser.getId()))
                    .thenReturn(Optional.of(testJar));

            assertThrows(BusinessLogicException.class, () -> jarsService.deleteJar(testJarId, testUser));

            assertNull(testJar.getDeletedAt());
            verify(jarsRepository, never()).save(any());
            verifyNoInteractions(auditService);
        }

        @Test
        @DisplayName("Delete: Jar not found or wrong owner (BOLA) must throw ResourceNotFoundException")
        void deleteShouldThrowWhenJarNotFoundOrWrongOwner() {
            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(testJarId, testUser.getId()))
                    .thenReturn(Optional.empty());

            assertThrows(ResourceNotFoundException.class, () -> jarsService.deleteJar(testJarId, testUser));
        }
    }

    @Nested
    @DisplayName("Deposit Tests")
    class DepositTests {

        @ParameterizedTest(name = "Deposit should reject zero or negative amount: {0}")
        @ValueSource(strings = {"0", "0.00", "-0.01", "-500.00"})
        void depositShouldRejectNonPositiveAmounts(String invalidAmount) {
            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal(invalidAmount), "Test");

            assertThrows(BusinessLogicException.class, () ->
                    jarsService.deposit(testJarId, testUser, request));

            // Verify database was not touched
            verifyNoInteractions(jarsRepository);
            verifyNoInteractions(transactionsRepository);
        }

        @Test
        @DisplayName("Deposit: Jar not found or wrong owner (BOLA) must throw ResourceNotFoundException")
        void depositShouldThrowWhenJarNotFoundOrWrongOwner() {
            UUID wrongJarId = UUID.randomUUID();
            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal("50.00"), "Deposit");

            // Mock repository returning empty (either jar doesn't exist OR belongs to someone else)
            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(wrongJarId, testUser.getId()))
                    .thenReturn(Optional.empty());

            assertThrows(ResourceNotFoundException.class, () ->
                    jarsService.deposit(wrongJarId, testUser, request));

            // Verify database was not touched
            verify(transactionsRepository, never()).save(any());
            verify(jarsRepository, never()).save(any());
        }
    }

    @Nested
    @DisplayName("Withdraw Operations")
    class WithdrawTests {

        @ParameterizedTest(name = "Withdraw should reject zero or negative amount: {0}")
        @ValueSource(strings = {"0", "0.00", "-0.01", "-10.00"})
        void withdrawShouldRejectNonPositiveAmounts(String invalidAmount) {
            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal(invalidAmount), "Invalid");

            assertThrows(BusinessLogicException.class, () ->
                    jarsService.withdraw(testJarId, testUser, request));

            verifyNoInteractions(jarsRepository);
            verifyNoInteractions(transactionsRepository);
        }

        @Test
        @DisplayName("Withdraw: Should reject when balance is insufficient")
        void withdrawShouldRejectInsufficientFunds() {
            // Balance is 200.00, trying to withdraw 200.01
            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal("200.01"), "Overdraft attempt");

            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(testJarId, testUser.getId()))
                    .thenReturn(Optional.of(testJar));

            BusinessLogicException ex = assertThrows(BusinessLogicException.class, () ->
                    jarsService.withdraw(testJarId, testUser, request));

            assertEquals("Not enough balance", ex.getMessage());
            verify(transactionsRepository, never()).save(any());
        }

        @Test
        @DisplayName("Withdraw: Exact balance withdrawal should succeed and leave 0.00")
        void withdrawExactBalanceShouldLeaveZero() {
            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal("200.00"), "Clear balance");

            when(jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(testJarId, testUser.getId()))
                    .thenReturn(Optional.of(testJar));
            when(jarsRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

            Jar result = jarsService.withdraw(testJarId, testUser, request);

            assertEquals(0, BigDecimal.ZERO.compareTo(result.getBalance()));
            verify(transactionsRepository, times(1)).save(any());
        }
    }

    @Nested
    @DisplayName("Transfers")
    class TransferTests {
        private Jar otherJar;

        @BeforeEach
        void setUpOtherJar() {
            this.otherJar = Jar.builder().id(UUID.randomUUID()).balance(new BigDecimal("10.50")).owner(testUser).build();
        }

        private void mockLockedJars(Jar... jars) {
            when(jarsRepository.findAllWithLockByIdInAndOwnerIdAndDeletedAtIsNullOrderById(
                    List.of(testJarId, otherJar.getId()), testUser.getId()
            )).thenReturn(List.of(jars));
        }

        private TransferRequest request(String amount) {
            return new TransferRequest(otherJar.getId(), new BigDecimal(amount), "Rent");
        }

        @ParameterizedTest(name = "Transfer: Should move the money when the giving jar is locked first: {0}")
        @ValueSource(booleans = {true, false})
        void transferShouldMoveMoney(boolean isFromFirst) {
            if (isFromFirst) mockLockedJars(testJar, otherJar);
            else mockLockedJars(otherJar, testJar);
            when(jarsRepository.saveAll(any())).thenAnswer(inv -> inv.getArgument(0));

            List<Jar> result = jarsService.transfer(testJarId, testUser, request("200.00"));

            assertEquals(List.of(testJar, otherJar), result);
            assertEquals(new BigDecimal("0.00"), testJar.getBalance());
            assertEquals(new BigDecimal("210.50"), otherJar.getBalance());

            ArgumentCaptor<Transaction> txCaptor = ArgumentCaptor.forClass(Transaction.class);
            verify(transactionsRepository, times(2)).save(txCaptor.capture());
            Transaction out = txCaptor.getAllValues().getFirst();
            Transaction in = txCaptor.getAllValues().getLast();
            assertEquals(TransactionType.TRANSFER_OUT, out.getType());
            assertSame(testJar, out.getAffectedJar());
            assertEquals(TransactionType.TRANSFER_IN, in.getType());
            assertSame(otherJar, in.getAffectedJar());
            assertNotNull(out.getCorrelationId());
            assertEquals(out.getCorrelationId(), in.getCorrelationId());
        }

        @Test
        @DisplayName("Transfer: Should reject when balance is insufficient")
        void transferShouldRejectInsufficientFunds() {
            mockLockedJars(testJar, otherJar);

            assertThrows(BusinessLogicException.class, () ->
                    jarsService.transfer(testJarId, testUser, request("200.01")));

            assertEquals(new BigDecimal("200.00"), testJar.getBalance());
            verifyNoInteractions(transactionsRepository);
        }

        @ParameterizedTest(name = "Transfer should reject zero or negative amount: {0}")
        @ValueSource(strings = {"0", "0.00", "-0.01"})
        void transferShouldRejectNonPositiveAmounts(String invalidAmount) {
            assertThrows(BusinessLogicException.class, () ->
                    jarsService.transfer(testJarId, testUser, request(invalidAmount)));

            verifyNoInteractions(jarsRepository, transactionsRepository);
        }

        @Test
        @DisplayName("Transfer: Should reject the same jar on both sides")
        void transferShouldRejectSameJar() {
            TransferRequest request = new TransferRequest(testJarId, BigDecimal.ONE, null);

            assertThrows(BusinessLogicException.class, () -> jarsService.transfer(testJarId, testUser, request));

            verifyNoInteractions(jarsRepository, transactionsRepository);
        }

        @Test
        @DisplayName("Transfer: Either jar not found or of another user (BOLA) must throw ResourceNotFoundException")
        void transferShouldThrowWhenAJarIsNotFoundOrWrongOwner() {
            mockLockedJars(testJar);

            assertThrows(ResourceNotFoundException.class, () ->
                    jarsService.transfer(testJarId, testUser, request("1.00")));

            verifyNoInteractions(transactionsRepository);
        }
    }

    @Nested
    @DisplayName("Income Distribution Operations")
    class IncomeDistributionTests {

        @ParameterizedTest(name = "Distribute should reject zero or negative income: {0}")
        @ValueSource(strings = {"0", "0.00", "-0.01"})
        void distributeShouldRejectNonPositiveIncome(String invalidAmount) {
            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal(invalidAmount), "Nothing");

            assertThrows(BusinessLogicException.class, () -> jarsService.distributeIncome(testUser, request));

            verifyNoInteractions(jarsRepository, transactionsRepository);
        }

        @Test
        @DisplayName("Distribute: Should fail if jar coefficients do not sum to exactly 1.00")
        void distributeShouldFailIfCoefficientsDoNotSumToOne() {
            // Jar 1: 50%, Jar 2: 40% -> Total = 90% (Missing 10%)
            Jar jar2 = Jar.builder()
                    .id(UUID.randomUUID())
                    .coefficient(new BigDecimal("0.40"))
                    .owner(testUser)
                    .build();

            when(jarsRepository.findAllWithLockByOwnerIdAndDeletedAtIsNullOrderById(testUser.getId())).thenReturn(List.of(testJar, jar2));

            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal("1000.00"), "Paycheck");

            BusinessLogicException ex = assertThrows(BusinessLogicException.class, () ->
                    jarsService.distributeIncome(testUser, request));

            assertTrue(ex.getMessage().contains("exactly 100%"));
            verify(jarsRepository, never()).saveAll(any());
            verifyNoInteractions(transactionsRepository);
        }

        @ParameterizedTest(name = "Distribute: {0} over {1} should give {2}")
        @CsvSource({
                "100.00, 0.3333 0.3333 0.3334, 33.33 33.33 33.34",
                "0.01,   0.5 0.5,              0.01 0.00",
                "0.05,   0.5 0.5,              0.03 0.02",
                "10.00,  0.125 0.875,          1.25 8.75",
                "99.99,  0.2 0.2 0.2 0.2 0.2,  20.03 19.99 19.99 19.99 19.99"
        })
        void distributeShouldNotLoseOrCreateCents(BigDecimal income, String coefficients, String expectedShares) {
            List<Jar> jars = Arrays.stream(coefficients.split(" "))
                    .map(c -> Jar.builder().balance(BigDecimal.ZERO).coefficient(new BigDecimal(c)).build())
                    .toList();
            when(jarsRepository.findAllWithLockByOwnerIdAndDeletedAtIsNullOrderById(testUser.getId())).thenReturn(jars);
            when(jarsRepository.saveAll(any())).thenAnswer(inv -> inv.getArgument(0));

            List<Jar> result = jarsService.distributeIncome(testUser, new MoneyOpRequest(income, "Cents"));

            String shares = result.stream()
                    .map(jar -> jar.getBalance().toPlainString())
                    .collect(Collectors.joining(" "));
            assertEquals(expectedShares, shares);
            assertEquals(0, income.compareTo(
                    result.stream().map(Jar::getBalance).reduce(BigDecimal.ZERO, BigDecimal::add)
            ));
        }

        @Test
        @DisplayName("Distribute: All transactions must share the same correlation ID")
        void distributeShouldShareSameCorrelationIdAcrossAllTransactions() {
            // Setup two jars summing to 100% (50% and 50%)
            Jar jar2 = Jar.builder()
                    .id(UUID.randomUUID())
                    .name("Education")
                    .balance(new BigDecimal("100.00"))
                    .coefficient(new BigDecimal("0.50"))
                    .owner(testUser)
                    .build();

            when(jarsRepository.findAllWithLockByOwnerIdAndDeletedAtIsNullOrderById(testUser.getId())).thenReturn(List.of(testJar, jar2));
            when(jarsRepository.saveAll(any())).thenAnswer(inv -> inv.getArgument(0));

            MoneyOpRequest request = new MoneyOpRequest(new BigDecimal("1000.00"), "Bonus");
            jarsService.distributeIncome(testUser, request);

            // Capture all saved transactions
            ArgumentCaptor<Transaction> txCaptor = ArgumentCaptor.forClass(Transaction.class);
            verify(transactionsRepository, times(2)).save(txCaptor.capture());

            List<Transaction> savedTxs = txCaptor.getAllValues();
            UUID correlationId1 = savedTxs.get(0).getCorrelationId();
            UUID correlationId2 = savedTxs.get(1).getCorrelationId();

            assertEquals("Bonus", savedTxs.getFirst().getDescription());
            assertNotNull(correlationId1);
            assertEquals(correlationId1, correlationId2, "All transactions in a distribution split MUST share the same correlationId");
        }
    }
}
