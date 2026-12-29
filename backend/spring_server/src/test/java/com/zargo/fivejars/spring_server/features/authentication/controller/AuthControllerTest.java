package com.zargo.fivejars.spring_server.features.authentication.controller;

import com.zargo.fivejars.spring_server.common.exceptions.GlobalExceptionHandler;
import com.zargo.fivejars.spring_server.features.authentication.services.AuthService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.util.stream.Stream;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@DisplayName("Auth Controller Test: Registration Input")
class AuthControllerTest {
    private AuthService authService;
    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        this.authService = mock(AuthService.class);
        this.mockMvc = MockMvcBuilders.standaloneSetup(new AuthController(authService))
                .setControllerAdvice(new GlobalExceptionHandler())
                .build();
    }

    private static String body(String nickname, String email, String username, String password) {
        return """
                {"nickname": "%s", "email": "%s", "username": "%s", "password": "%s"}
                """.formatted(nickname, email, username, password);
    }

    static Stream<Arguments> invalidBodies() {
        return Stream.of(
                Arguments.of("missing fields", "{}"),
                Arguments.of("blank fields", body("", "", "", "")),
                Arguments.of("a short name", body("A", "alex@example.com", "alexander", "longenough")),
                Arguments.of("an invalid email", body("Alex", "alex.example.com", "alexander", "longenough")),
                Arguments.of("a short username", body("Alex", "alex@example.com", "alex", "longenough")),
                Arguments.of("a short password", body("Alex", "alex@example.com", "alexander", "too short"))
        );
    }

    @ParameterizedTest(name = "Should reject {0}")
    @MethodSource("invalidBodies")
    void registerShouldRejectInvalidInput(String ignoredName, String body) throws Exception {
        mockMvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isBadRequest());

        verifyNoInteractions(authService);
    }

    @Test
    @DisplayName("Should accept the shortest allowed values")
    void registerShouldAcceptValidInput() throws Exception {
        mockMvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                        .content(body("Al", "al@example.com", "alexa", "longenough")))
                .andExpect(status().isCreated());

        verify(authService).register(any());
    }
}
