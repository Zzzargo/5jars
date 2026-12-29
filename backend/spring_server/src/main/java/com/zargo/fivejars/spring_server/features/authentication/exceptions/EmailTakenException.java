package com.zargo.fivejars.spring_server.features.authentication.exceptions;

import com.zargo.fivejars.spring_server.common.exceptions.UniqueConstraintViolationException;

public class EmailTakenException extends UniqueConstraintViolationException {
    public EmailTakenException() {
        super("This email is already used by another account");
    }
}
