package com.zargo.fivejars.spring_server.features.authentication.dtos;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// The minimum lengths must match the register form in the frontend
public record RegisterRequest(
        @NotBlank(message = "Name is required")
        @Size(min = 2, max = 50, message = "Name must have between 2 and 50 characters")
        String nickname,

        @NotBlank(message = "Email is required")
        @Email(message = "Email is invalid")
        @Size(max = 255, message = "Email must have at most 255 characters")
        String email,

        @NotBlank(message = "Username is required")
        @Size(min = 5, max = 50, message = "Username must have between 5 and 50 characters")
        String username,

        // BCrypt doesn't accept more than 72 bytes
        @NotBlank(message = "Password is required")
        @Size(min = 10, max = 72, message = "Password must have between 10 and 72 characters")
        String password
) {
}
