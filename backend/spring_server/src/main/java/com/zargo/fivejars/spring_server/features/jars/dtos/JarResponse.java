package com.zargo.fivejars.spring_server.features.jars.dtos;

import com.zargo.fivejars.spring_server.features.jars.models.JarColor;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record JarResponse(
        UUID id,
        String name,
        String description,
        BigDecimal balance,
        BigDecimal coefficient,
        JarColor color,
        Instant createdAt
) {
}