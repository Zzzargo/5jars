package com.zargo.fivejars.spring_server.features.jars.dtos;

import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;

public record MoneyOpRequest(
        @NotNull(message = "Amount is required")
        @Digits(integer = 13, fraction = 2, message = "Amount can have at most 13 digits and 2 decimals")
        BigDecimal amount,
        String description
) {
}