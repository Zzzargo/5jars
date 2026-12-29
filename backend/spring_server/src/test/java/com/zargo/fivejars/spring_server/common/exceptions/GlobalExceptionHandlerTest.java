package com.zargo.fivejars.spring_server.common.exceptions;

import com.zargo.fivejars.spring_server.features.users.exceptions.UserNotFoundException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;

import static org.assertj.core.api.Assertions.assertThat;

@DisplayName("Global Exception Handler Test: Exception types are logged but not sent")
@ExtendWith(OutputCaptureExtension.class)
class GlobalExceptionHandlerTest {
    private final GlobalExceptionHandler handler = new GlobalExceptionHandler();

    @Test
    @DisplayName("Business logic errors")
    void businessLogicException(CapturedOutput output) {
        var response = handler.handleBusinessLogicException(new BusinessLogicException("Not enough balance"));

        assertThat(response.getDetail()).isEqualTo("Not enough balance");
        assertThat(output).contains("BusinessLogicException: Not enough balance");
    }

    @Test
    @DisplayName("Missing resources, logged with the most specific type")
    void resourceNotFoundException(CapturedOutput output) {
        var response = handler.handleNotFound(new UserNotFoundException("alex"));

        assertThat(response.getDetail()).isEqualTo("User alex not found");
        assertThat(output).contains("UserNotFoundException: User alex not found");
    }

    @Test
    @DisplayName("Unexpected errors keep their message out of the response")
    void unexpectedException(CapturedOutput output) {
        var response = handler.handleGlobal(new CobolExecutionException("bad call"));

        assertThat(response.getDetail()).isEqualTo("Something went wrong");
        assertThat(output).contains("COBOL Execution Failed: bad call");
    }
}
