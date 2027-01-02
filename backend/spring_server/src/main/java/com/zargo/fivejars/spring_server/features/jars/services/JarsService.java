package com.zargo.fivejars.spring_server.features.jars.services;

import com.zargo.fivejars.spring_server.cobol_bridge.CobolEngine;
import com.zargo.fivejars.spring_server.cobol_bridge.IncomeShare;
import com.zargo.fivejars.spring_server.common.exceptions.BusinessLogicException;
import com.zargo.fivejars.spring_server.common.exceptions.ResourceNotFoundException;
import com.zargo.fivejars.spring_server.features.audit.models.AuditAction;
import com.zargo.fivejars.spring_server.features.audit.services.AuditService;
import com.zargo.fivejars.spring_server.features.jars.dtos.JarRequest;
import com.zargo.fivejars.spring_server.features.jars.dtos.MoneyOpRequest;
import com.zargo.fivejars.spring_server.features.jars.dtos.TransferRequest;
import com.zargo.fivejars.spring_server.features.jars.models.Jar;
import com.zargo.fivejars.spring_server.features.jars.models.JarColor;
import com.zargo.fivejars.spring_server.features.transactions.models.Transaction;
import com.zargo.fivejars.spring_server.features.transactions.models.TransactionType;
import com.zargo.fivejars.spring_server.features.jars.repository.JarsRepository;
import com.zargo.fivejars.spring_server.features.transactions.repository.TransactionsRepository;
import com.zargo.fivejars.spring_server.features.users.models.User;
import com.zargo.fivejars.spring_server.features.users.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Arrays;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class JarsService {
    private final JarsRepository jarsRepository;
    private final TransactionsRepository transactionsRepository;
    private final UserRepository userRepository;
    private final AuditService auditService;
    private final CobolEngine cobolEngine;

    public List<Jar> getJars(final UUID ownerId) {
        return jarsRepository.findAllByOwnerIdAndDeletedAtIsNull(ownerId);
    }

    @Transactional
    public Jar createJar(final JarRequest request, final User owner) {
        log.info(
                "Creating new jar '{}' for user '{}' with coefficient {}",
                request.name(), owner.getUsername(), request.coefficient()
        );

        userRepository.findWithLockById(owner.getId());

        // Validate coefficients sum
        List<Jar> currentJars = jarsRepository.findAllByOwnerIdAndDeletedAtIsNull(owner.getId());
        BigDecimal totalCoeff = currentJars.stream()
                .map(Jar::getCoefficient)
                .reduce(request.coefficient(), BigDecimal::add);

        if (totalCoeff.compareTo(BigDecimal.ONE) > 0) {
            throw new BusinessLogicException("Jar coefficients must not sum up to more than 100%");
        }

        Jar jar = Jar.builder()
                .name(request.name())
                .description(request.description())
                .coefficient(request.coefficient())
                .color(request.color() != null ? request.color() : leastUsedColor(currentJars))
                .owner(owner)
                // Defaults
                .balance(BigDecimal.ZERO)
                .createdAt(Instant.now())
                .build();

        Jar savedJar = jarsRepository.save(jar);
        auditService.record(
                owner.getId(), AuditAction.JAR_CREATED, savedJar.getId(), null, auditedFields(savedJar)
        );
        return savedJar;
    }

    @Transactional
    public Jar updateJar(final UUID jarId, final User user, final JarRequest request) {
        userRepository.findWithLockById(user.getId());

        Jar jar = jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(jarId, user.getId()).orElseThrow(
                () -> new ResourceNotFoundException("Jar not found")
        );

        // Validate coefficients sum, with the new coefficient instead of the current one
        BigDecimal totalCoeff = jarsRepository.findAllByOwnerIdAndDeletedAtIsNull(user.getId()).stream()
                .filter(other -> !other.getId().equals(jarId))
                .map(Jar::getCoefficient)
                .reduce(request.coefficient(), BigDecimal::add);

        // Jars already over 100% can still be renamed or lowered
        boolean isRaised = request.coefficient().compareTo(jar.getCoefficient()) > 0;
        if (isRaised && totalCoeff.compareTo(BigDecimal.ONE) > 0) {
            throw new BusinessLogicException("Jar coefficients must not sum up to more than 100%");
        }

        final Map<String, Object> before = auditedFields(jar);

        jar.setName(request.name());
        jar.setDescription(request.description());
        jar.setCoefficient(request.coefficient());
        if (request.color() != null) {
            jar.setColor(request.color());
        }

        auditService.record(user.getId(), AuditAction.JAR_UPDATED, jarId, before, auditedFields(jar));

        return jarsRepository.save(jar);
    }

    /**
     * Hides the jar instead of erasing it, so its transactions can still be traced.
     */
    @Transactional
    public void deleteJar(final UUID jarId, final User user) {
        Jar jar = jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(jarId, user.getId()).orElseThrow(
                () -> new ResourceNotFoundException("Jar not found")
        );

        if (jar.getBalance().signum() != 0) {
            throw new BusinessLogicException("Only empty jars can be deleted. Withdraw the money first");
        }

        jar.setDeletedAt(Instant.now());
        jarsRepository.save(jar);
        auditService.record(user.getId(), AuditAction.JAR_DELETED, jarId, auditedFields(jar), null);
        log.info("User '{}' deleted jar '{}' ({})", user.getUsername(), jar.getName(), jarId);
    }

    // The balance is left out because the transactions already trace it
    private static Map<String, Object> auditedFields(final Jar jar) {
        final Map<String, Object> fields = new HashMap<>();  // Unlike Map.of, allows a null description
        fields.put("name", jar.getName());
        fields.put("description", jar.getDescription());
        fields.put("coefficient", jar.getCoefficient());
        fields.put("color", jar.getColor());
        return fields;
    }

    // The first unused color or, once all are taken, the first of those used the least
    private static JarColor leastUsedColor(final List<Jar> jars) {
        return Arrays.stream(JarColor.values())
                .min(Comparator.comparingLong(
                        color -> jars.stream().filter(jar -> jar.getColor() == color).count()
                        )
                ).orElseThrow();
    }

    private static void requirePositive(final BigDecimal amount) {
        if (amount.signum() <= 0) {
            throw new BusinessLogicException("Amount must be greater than 0");
        }
    }

    @Transactional
    public List<Jar> distributeIncome(final User user, final MoneyOpRequest request) {
        final BigDecimal totalAmount = request.amount();

        requirePositive(totalAmount);

        List<Jar> jars = jarsRepository.findAllWithLockByOwnerIdAndDeletedAtIsNullOrderById(user.getId());

        // Validate coefficients sum
        BigDecimal totalCoeff = jars.stream()
                .map(Jar::getCoefficient)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        if (totalCoeff.compareTo(new BigDecimal("1")) != 0) {
            throw new BusinessLogicException("Jar coefficients must sum to exactly 100% before distributing income.");
        }

        UUID correlationId = UUID.randomUUID(); // Same correlation ID for all transactions

        // In the same order as the jars
        final List<IncomeShare> shares = cobolEngine.distribute(
                totalAmount,
                jars.stream().map(Jar::getBalance).toList(),
                jars.stream().map(Jar::getCoefficient).toList()
        );

        for (int i = 0; i < jars.size(); i++) {
            final Jar jar = jars.get(i);
            final BigDecimal share = shares.get(i).share();
            jar.setBalance(shares.get(i).newBalance());

            // Save the transaction
            Transaction tx = Transaction.builder()
                    .initiator(user)
                    .affectedJar(jar)
                    .amount(share)
                    .type(TransactionType.INCOME_DISTRIBUTION)
                    .correlationId(correlationId)
                    .createdAt(Instant.now())
                    .description(request.description())
                    .build();

            transactionsRepository.save(tx);
        }

        return jarsRepository.saveAll(jars);
    }

    @Transactional
    public Jar deposit(final UUID jarId, final User user, final MoneyOpRequest request) {
        final BigDecimal amount = request.amount();

        requirePositive(amount);

        Jar jar = jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(jarId, user.getId()).orElseThrow(
                () -> new ResourceNotFoundException("Jar not found")
        );

        BigDecimal newBalance = cobolEngine.deposit(jar.getBalance(), amount);

        jar.setBalance(newBalance);

        Transaction transaction = Transaction.builder()
                .initiator(user)
                .affectedJar(jar)
                .amount(amount)
                .type(TransactionType.DEPOSIT)
                .description(request.description())
                .createdAt(Instant.now())
                .correlationId(UUID.randomUUID())
                .build();

        transactionsRepository.save(transaction);

        return jarsRepository.save(jar);
    }

    @Transactional
    public Jar withdraw(final UUID accId, final User user, final MoneyOpRequest request) {
        final BigDecimal amount = request.amount();

        requirePositive(amount);

        Jar jar = jarsRepository.findWithLockByIdAndOwnerIdAndDeletedAtIsNull(accId, user.getId()).orElseThrow(
                () -> new ResourceNotFoundException("Jar not found")
        );

        if (jar.getBalance().compareTo(amount) < 0) {
            throw new BusinessLogicException("Not enough balance");
        }

        jar.setBalance(cobolEngine.withdraw(jar.getBalance(), amount));

        Transaction transaction = Transaction.builder()
                .initiator(user)
                .affectedJar(jar)
                .amount(amount)
                .type(TransactionType.WITHDRAWAL)
                .description(request.description())
                .createdAt(Instant.now())
                .correlationId(UUID.randomUUID())
                .build();

        transactionsRepository.save(transaction);

        return jarsRepository.save(jar);
    }

    /**
     * Moves money between two jars of the same user.
     * @return the updated jars: first the one that gave the money, then the one that received it
     */
    @Transactional
    public List<Jar> transfer(final UUID fromJarId, final User user, final TransferRequest request) {
        final UUID toJarId = request.toJarId();
        final BigDecimal amount = request.amount();

        if (fromJarId.equals(toJarId)) {
            throw new BusinessLogicException("Can't transfer money to the same jar");
        }
        requirePositive(amount);

        // Both are locked with a single query, see the repository
        final List<Jar> jars = jarsRepository.findAllWithLockByIdInAndOwnerIdAndDeletedAtIsNullOrderById(
                List.of(fromJarId, toJarId), user.getId()
        );
        if (jars.size() != 2) {
            throw new ResourceNotFoundException("Jar not found");
        }
        final boolean isFromFirst = jars.getFirst().getId().equals(fromJarId);
        final Jar fromJar = isFromFirst ? jars.getFirst() : jars.getLast();
        final Jar toJar = isFromFirst ? jars.getLast() : jars.getFirst();

        if (fromJar.getBalance().compareTo(amount) < 0) {
            throw new BusinessLogicException("Not enough balance");
        }

        fromJar.setBalance(cobolEngine.withdraw(fromJar.getBalance(), amount));
        toJar.setBalance(cobolEngine.deposit(toJar.getBalance(), amount));

        final Transaction.TransactionBuilder transaction = Transaction.builder()
                .initiator(user)
                .amount(amount)
                .description(request.description())
                .createdAt(Instant.now())
                .correlationId(UUID.randomUUID()); // Links the two transactions
        transactionsRepository.save(transaction.affectedJar(fromJar).type(TransactionType.TRANSFER_OUT).build());
        transactionsRepository.save(transaction.affectedJar(toJar).type(TransactionType.TRANSFER_IN).build());

        return jarsRepository.saveAll(List.of(fromJar, toJar));
    }
}
