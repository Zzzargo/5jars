package com.zargo.fivejars.spring_server.cobol_bridge;

import java.math.BigDecimal;

/// What a jar gets from an income and its balance afterwards
public record IncomeShare(BigDecimal share, BigDecimal newBalance) {
}
