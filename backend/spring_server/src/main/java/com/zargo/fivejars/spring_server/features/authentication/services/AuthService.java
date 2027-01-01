package com.zargo.fivejars.spring_server.features.authentication.services;

import com.zargo.fivejars.spring_server.common.exceptions.BusinessLogicException;
import com.zargo.fivejars.spring_server.features.audit.models.AuditAction;
import com.zargo.fivejars.spring_server.features.audit.services.AuditService;
import com.zargo.fivejars.spring_server.features.authentication.exceptions.EmailTakenException;
import com.zargo.fivejars.spring_server.features.authentication.exceptions.InvalidCredentialsException;
import com.zargo.fivejars.spring_server.features.authentication.exceptions.UsernameTakenException;
import com.zargo.fivejars.spring_server.features.authentication.dtos.AuthResponse;
import com.zargo.fivejars.spring_server.features.authentication.dtos.LoginRequest;
import com.zargo.fivejars.spring_server.features.authentication.dtos.RegisterRequest;
import com.zargo.fivejars.spring_server.features.users.dtos.ChangePasswordRequest;
import com.zargo.fivejars.spring_server.features.users.dtos.UserResponse;
import com.zargo.fivejars.spring_server.features.users.exceptions.UserNotFoundException;
import com.zargo.fivejars.spring_server.features.users.repository.UserRepository;
import com.zargo.fivejars.spring_server.features.users.models.User;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class AuthService {
    private static final int BCRYPT_MAX_BYTES = 72;

    private final AuthenticationManager authenticationManager;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuditService auditService;

    public AuthResponse register(final RegisterRequest request) {
        if (userRepository.findUserByUsername(request.username()).isPresent()) {
            throw new UsernameTakenException(request.username());
        }

        // The same address must not be registered twice with different casing
        final String email = request.email().toLowerCase(Locale.ROOT);
        if (userRepository.existsByEmail(email)) {
            throw new EmailTakenException();
        }

        var user = User.builder()
                .username(request.username())
                .nickname(request.nickname())
                .email(email)
                .passwordHash(passwordEncoder.encode(request.password()))
                .build();

        user = userRepository.save(user);  // Let the db generate a UUID before using it for jwt generation
        var token = jwtService.generateToken(user);
        return new AuthResponse(token, UserResponse.from(user));
    }

    public AuthResponse login(final LoginRequest request) {
        Authentication auth;
        try {
            auth = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(request.username(), request.password())
            );
        } catch (AuthenticationException e) {
            log.warn("Failed login attempt for username {}", request.username());
            throw new InvalidCredentialsException();
        }

        // This runs only if exceptions were not thrown
        var user = (User) auth.getPrincipal();
        assert user != null;  // To be sure. The user can't be null because the auth manager throws an exception inside
        var token = jwtService.generateToken(user);
        return new AuthResponse(token, UserResponse.from(user));
    }

    /**
     * Logs the user out everywhere else.
     * @return a new token, because the one used for this request no longer works either
     */
    @Transactional
    public AuthResponse changePassword(final UUID userId, final ChangePasswordRequest request) {
        final User user = userRepository.findWithLockById(userId).orElseThrow(UserNotFoundException::new);

        // Not InvalidCredentialsException: its status is 401, which makes the app log out
        if (!passwordEncoder.matches(request.currentPassword(), user.getPasswordHash())) {
            log.warn("User {} entered a wrong current password", userId);
            throw new BusinessLogicException("Current password is incorrect");
        }
        if (request.newPassword().equals(request.currentPassword())) {
            throw new BusinessLogicException("New password must be different from the current one");
        }
        // Letters like ș take 2 bytes, so the limit in characters isn't enough
        if (request.newPassword().getBytes(StandardCharsets.UTF_8).length > BCRYPT_MAX_BYTES) {
            throw new BusinessLogicException("New password is too long");
        }

        user.changePassword(passwordEncoder.encode(request.newPassword()));
        userRepository.save(user);
        auditService.record(userId, AuditAction.USER_PASSWORD_CHANGED, userId, null, null);

        return new AuthResponse(jwtService.generateToken(user), UserResponse.from(user));
    }
}
