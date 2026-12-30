package com.zargo.fivejars.spring_server.features.audit.services;

import com.zargo.fivejars.spring_server.features.audit.models.AuditAction;
import com.zargo.fivejars.spring_server.features.audit.models.AuditLogEntry;
import com.zargo.fivejars.spring_server.features.audit.repository.AuditLogRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuditService {
    private final AuditLogRepository auditLogRepository;

    /**
     * Records an action. Must be called from the transaction that makes the change, so that both are saved or neither.
     * <p>
     * Entries can never be edited or erased, so don't put secrets or personal data (passwords, emails, nicknames)
     * in {@code before} and {@code after}. For those, the action itself says enough.
     *
     * @param actorId the user who did it, or null if the system did it by itself
     * @param before  the relevant fields before the action, or null
     * @param after   the relevant fields after the action, or null
     */
    @Transactional(propagation = Propagation.MANDATORY)
    public void record(
            final UUID actorId,
            final AuditAction action,
            final UUID entityId,
            final Map<String, Object> before,
            final Map<String, Object> after
    ) {
        auditLogRepository.save(AuditLogEntry.builder()
                .actorId(actorId)
                .action(action)
                .entityType(action.getEntityType())
                .entityId(entityId)
                .before(before)
                .after(after)
                .createdAt(Instant.now())
                .build());
    }
}
