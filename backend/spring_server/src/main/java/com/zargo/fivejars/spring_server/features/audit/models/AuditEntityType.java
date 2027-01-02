package com.zargo.fivejars.spring_server.features.audit.models;

/// The kinds of things that audited actions affect. The names are saved in the database, so don't rename them
public enum AuditEntityType {
    JAR,
    USER
}
