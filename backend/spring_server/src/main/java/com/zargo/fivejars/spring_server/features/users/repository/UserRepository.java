package com.zargo.fivejars.spring_server.features.users.repository;

import com.zargo.fivejars.spring_server.features.users.models.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, UUID> {
    Optional<User> findUserByUsername(String username);

    Optional<User> findUserById(UUID id);

    boolean existsByEmail(String email);
}
