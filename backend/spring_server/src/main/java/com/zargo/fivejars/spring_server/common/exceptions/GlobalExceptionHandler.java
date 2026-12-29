package com.zargo.fivejars.spring_server.common.exceptions;

import com.zargo.fivejars.spring_server.features.authentication.exceptions.InvalidCredentialsException;
import com.zargo.fivejars.spring_server.features.authentication.exceptions.InvalidTokenException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.security.authorization.AuthorizationDeniedException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.time.Instant;
import java.util.stream.Collectors;

@Slf4j
@RestControllerAdvice
/// This is the base exception handler for anything that goes wrong at any of the controllers or deeper
/// Exception messages are shown to the user, so the exception type goes only to the logs
public class GlobalExceptionHandler {
    @ExceptionHandler(exception = ResourceNotFoundException.class)
    public ProblemDetail handleNotFound(final ResourceNotFoundException e) {
        logWarning(e);

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(HttpStatus.NOT_FOUND, e.getMessage());
        pd.setTitle("Resource Not Found");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    @ExceptionHandler(UniqueConstraintViolationException.class)
    public ProblemDetail handleUniqueConstraintViolation(final UniqueConstraintViolationException e) {
        logWarning(e);

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(HttpStatus.CONFLICT, e.getMessage());
        pd.setTitle("Unique Constraint Violation");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    @ExceptionHandler(BusinessLogicException.class)
    public ProblemDetail handleBusinessLogicException(final BusinessLogicException e) {
        logWarning(e);

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(HttpStatus.BAD_REQUEST, e.getMessage());
        pd.setTitle("Business Logic Exception");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    // Thrown when a @Valid request body breaks the constraints of its DTO
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ProblemDetail handleInvalidRequest(final MethodArgumentNotValidException e) {
        // Sorted because the order of the errors isn't guaranteed
        final String detail = e.getBindingResult().getFieldErrors().stream()
                .map(FieldError::getDefaultMessage)
                .sorted()
                .collect(Collectors.joining(". "));
        log.warn("Invalid request: {}", detail);

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(HttpStatus.BAD_REQUEST, detail);
        pd.setTitle("Invalid Request");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    @ExceptionHandler(InvalidCredentialsException.class)
    public ProblemDetail handleInvalidCredentials(final InvalidCredentialsException e) {
        logWarning(e);

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(HttpStatus.UNAUTHORIZED, e.getMessage());
        pd.setTitle("Invalid Credentials");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    @ExceptionHandler(AuthorizationDeniedException.class)
    public ProblemDetail handleAuthorizationDenied(final AuthorizationDeniedException e) {
        log.warn("{}. It's possible that a user attempted to access unowned data", e.getMessage());

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(HttpStatus.FORBIDDEN, e.getMessage());
        pd.setTitle("Access Denied");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    @ExceptionHandler(InvalidTokenException.class)
    public ProblemDetail handleInvalidJwt(final InvalidTokenException e) {
        logWarning(e);

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(HttpStatus.UNAUTHORIZED, e.getMessage());
        pd.setTitle("Authentication Failed");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    @ExceptionHandler(Exception.class)
    public ProblemDetail handleGlobal(final Exception e) {
        log.error("An unexpected error occurred at the API level: {}", e.getMessage(), e);

        ProblemDetail pd = ProblemDetail.forStatusAndDetail(
                HttpStatus.INTERNAL_SERVER_ERROR,
                "Something went wrong"
        );
        pd.setTitle("Server Error");
        pd.setProperty("timestamp", Instant.now());
        return pd;
    }

    private static void logWarning(final Exception e) {
        log.warn("{}: {}", e.getClass().getSimpleName(), e.getMessage());
    }
}