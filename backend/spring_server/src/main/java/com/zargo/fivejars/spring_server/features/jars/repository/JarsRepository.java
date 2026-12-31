package com.zargo.fivejars.spring_server.features.jars.repository;

import com.zargo.fivejars.spring_server.features.jars.models.Jar;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface JarsRepository extends JpaRepository<Jar, UUID> {
    // Deleted jars stay in the table for traceability, so every method must leave them out

    List<Jar> findAllByOwnerIdAndDeletedAtIsNull(UUID ownerId);

    // The methods below lock the rows until the end of the transaction. Any change to an existing jar must read it
    // through them, otherwise two simultaneous operations could overwrite each other

    // The methods for several jars are ordered so that simultaneous operations lock them in the same order and can't
    // deadlock
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    List<Jar> findAllWithLockByOwnerIdAndDeletedAtIsNullOrderById(UUID ownerId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    List<Jar> findAllWithLockByIdInAndOwnerIdAndDeletedAtIsNullOrderById(Collection<UUID> ids, UUID ownerId);

    // The extra condition for the owner ID is mandatory for security
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<Jar> findWithLockByIdAndOwnerIdAndDeletedAtIsNull(UUID id, UUID ownerId);
}