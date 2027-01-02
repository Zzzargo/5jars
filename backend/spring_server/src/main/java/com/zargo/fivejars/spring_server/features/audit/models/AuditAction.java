package com.zargo.fivejars.spring_server.features.audit.models;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

/// Everything that gets recorded in the audit log. To record something new, add it here: no migration is needed.
/// The names are saved in the database, so don't rename the existing ones
@Getter
@RequiredArgsConstructor
public enum AuditAction {
    JAR_CREATED(AuditEntityType.JAR),
    JAR_UPDATED(AuditEntityType.JAR),
    JAR_DELETED(AuditEntityType.JAR),
    USER_NICKNAME_CHANGED(AuditEntityType.USER),
    USER_PASSWORD_CHANGED(AuditEntityType.USER);

    private final AuditEntityType entityType;
}
