package com.zargo.fivejars.spring_server.features.users.repository;

import com.zargo.fivejars.spring_server.features.users.models.User;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, UUID> {
    Optional<User> findUserByUsername(String username);

    Optional<User> findUserById(UUID id);

    // Locks the user until the end of the transaction. Any change to jar coefficients must do this first, otherwise two
    // simultaneous changes could exceed 100% together
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<User> findWithLockById(UUID id);

    boolean existsByEmail(String email);
}
