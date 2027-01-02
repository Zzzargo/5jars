package com.zargo.fivejars.spring_server.features.users.services;

import com.zargo.fivejars.spring_server.common.exceptions.BusinessLogicException;
import com.zargo.fivejars.spring_server.features.audit.models.AuditAction;
import com.zargo.fivejars.spring_server.features.audit.services.AuditService;
import com.zargo.fivejars.spring_server.features.authentication.services.AuthService;
import com.zargo.fivejars.spring_server.features.authentication.services.JwtService;
import com.zargo.fivejars.spring_server.features.users.dtos.ChangePasswordRequest;
import com.zargo.fivejars.spring_server.features.users.models.User;
import com.zargo.fivejars.spring_server.features.users.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Base64;
import java.util.Optional;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@DisplayName("Account Changes Test: Nickname And Password")
class AccountChangesTest {
    private static final String PASSWORD = "the old password";

    private final UserRepository userRepository = mock(UserRepository.class);
    private final AuditService auditService = mock(AuditService.class);
    private final PasswordEncoder passwordEncoder = new BCryptPasswordEncoder(4);  // The fastest
    private final JwtService jwtService = new JwtService();
    private final UserService userService = new UserService(userRepository, auditService);
    private final AuthService authService = new AuthService(
            mock(AuthenticationManager.class), userRepository, passwordEncoder, jwtService, auditService
    );

    private User user;

    @BeforeEach
    void setUp() {
        ReflectionTestUtils.setField(jwtService, "secretKey", Base64.getEncoder().encodeToString(new byte[64]));
        ReflectionTestUtils.setField(jwtService, "jwtExpiration", 60_000L);

        this.user = User.builder()
                .id(UUID.randomUUID())
                .username("alexander")
                .nickname("Alex")
                .passwordHash(passwordEncoder.encode(PASSWORD))
                .build();
        when(userRepository.findWithLockById(user.getId())).thenReturn(Optional.of(user));
        when(userRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));
    }

    @Test
    @DisplayName("Nickname: Should change, without the names in the audit log")
    void shouldChangeTheNickname() {
        assertEquals("Sasha", userService.changeNickname(user.getId(), "Sasha").getNickname());

        verify(auditService).record(user.getId(), AuditAction.USER_NICKNAME_CHANGED, user.getId(), null, null);
    }

    @Test
    @DisplayName("Nickname: Should not record a change when it's the same")
    void shouldNotRecordTheSameNickname() {
        userService.changeNickname(user.getId(), "Alex");

        verifyNoInteractions(auditService);
    }

    @Test
    @DisplayName("Password: Should change and leave only the new token valid")
    void shouldChangeThePassword() {
        final String oldToken = jwtService.generateToken(user);
        assertTrue(jwtService.isTokenValid(oldToken, user));

        final String newToken = authService.changePassword(
                user.getId(), new ChangePasswordRequest(PASSWORD, "the new password")
        ).token();

        assertTrue(passwordEncoder.matches("the new password", user.getPasswordHash()));
        assertFalse(jwtService.isTokenValid(oldToken, user));
        assertTrue(jwtService.isTokenValid(newToken, user));
        verify(auditService).record(user.getId(), AuditAction.USER_PASSWORD_CHANGED, user.getId(), null, null);
    }

    @ParameterizedTest(name = "Password: Should answer \"{2}\"")
    @CsvSource({
            "a wrong password, the new password, Current password is incorrect",
            "the old password, the old password, New password must be different from the current one",
            // 40 characters, but 80 bytes
            "the old password, șșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșșș, New password is too long",
    })
    void shouldRejectThePassword(String current, String changed, String message) {
        final ChangePasswordRequest request = new ChangePasswordRequest(current, changed);

        final var e = assertThrows(
                BusinessLogicException.class, () -> authService.changePassword(user.getId(), request)
        );

        assertEquals(message, e.getMessage());
        assertTrue(passwordEncoder.matches(PASSWORD, user.getPasswordHash()));
        assertEquals(0, user.getTokenVersion());
        verifyNoInteractions(auditService);
    }
}
