package com.zargo.fivejars.spring_server.features.audit.repository;

import com.zargo.fivejars.spring_server.features.audit.models.AuditLogEntry;
import org.springframework.data.repository.Repository;

import java.util.UUID;

// Not a JpaRepository, because the log can only grow and that one has methods for deleting
public interface AuditLogRepository extends Repository<AuditLogEntry, UUID> {
    AuditLogEntry save(AuditLogEntry entry);
}
