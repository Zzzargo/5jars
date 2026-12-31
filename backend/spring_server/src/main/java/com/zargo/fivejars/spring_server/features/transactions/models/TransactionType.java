package com.zargo.fivejars.spring_server.features.transactions.models;

public enum TransactionType {
    INCOME_DISTRIBUTION,
    DEPOSIT,
    WITHDRAWAL,
    // A transfer is a pair of transactions with the same correlation ID, one for each jar
    TRANSFER_OUT,
    TRANSFER_IN
}
