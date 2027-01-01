package com.zargo.fivejars.spring_server.features.jars.dtos;

import com.zargo.fivejars.spring_server.features.jars.models.JarColor;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;

// The fields of a jar that its owner can choose, both when creating and when editing it
public record JarRequest(
        @NotBlank(message = "Jar name is required")
        @Size(max = 100, message = "Jar name must be under 100 characters")
        String name,

        @Size(max = 255, message = "Description too long")
        String description,

        @NotNull(message = "Coefficient is required")
        @DecimalMin(value = "0", message = "Coefficient cannot be negative")
        @DecimalMax(value = "1", message = "Coefficient cannot exceed 100%")
        @Digits(integer = 1, fraction = 4, message = "Coefficient can have at most 2 decimals as a percentage")
        BigDecimal coefficient,

        // Optional: without it, a new jar gets an unused color and an existing one keeps its own
        JarColor color
) {}