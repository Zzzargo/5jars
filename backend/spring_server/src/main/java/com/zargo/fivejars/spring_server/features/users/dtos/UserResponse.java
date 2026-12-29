package com.zargo.fivejars.spring_server.features.users.dtos;

import com.zargo.fivejars.spring_server.features.users.models.User;

import java.time.Instant;
import java.util.UUID;

public record UserResponse(UUID id, String username, String nickname, Instant createdAt) {
    public static UserResponse from(final User user) {
        return new UserResponse(user.getId(), user.getUsername(), user.getNickname(), user.getCreatedAt());
    }
}
