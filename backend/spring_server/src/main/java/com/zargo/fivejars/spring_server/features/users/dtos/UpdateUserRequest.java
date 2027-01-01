package com.zargo.fivejars.spring_server.features.users.dtos;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// The fields that users can change freely. The limits are the same as at sign-up
public record UpdateUserRequest(
        @NotBlank(message = "Name is required")
        @Size(min = 2, max = 50, message = "Name must have between 2 and 50 characters")
        String nickname
) {
}
