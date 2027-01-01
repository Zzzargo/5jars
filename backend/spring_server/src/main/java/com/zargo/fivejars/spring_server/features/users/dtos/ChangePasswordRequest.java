package com.zargo.fivejars.spring_server.features.users.dtos;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// The limits of the new password are the same as at sign-up
public record ChangePasswordRequest(
        @NotBlank(message = "Current password is required")
        String currentPassword,

        @NotBlank(message = "New password is required")
        @Size(min = 10, max = 72, message = "New password must have between 10 and 72 characters")
        String newPassword
) {
}
