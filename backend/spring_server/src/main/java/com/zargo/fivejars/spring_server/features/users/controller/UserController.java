package com.zargo.fivejars.spring_server.features.users.controller;

import com.zargo.fivejars.spring_server.features.authentication.dtos.AuthResponse;
import com.zargo.fivejars.spring_server.features.authentication.services.AuthService;
import com.zargo.fivejars.spring_server.features.users.dtos.ChangePasswordRequest;
import com.zargo.fivejars.spring_server.features.users.dtos.UpdateUserRequest;
import com.zargo.fivejars.spring_server.features.users.dtos.UserResponse;
import com.zargo.fivejars.spring_server.features.users.models.User;
import com.zargo.fivejars.spring_server.features.users.services.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {
    private final UserService userService;
    private final AuthService authService;

    @GetMapping("/{username}")
    // Don't allow users other than [username] to access the endpoint
    @PreAuthorize("#username == authentication.principal.username")
    public UserResponse getUser(@PathVariable final String username) {
        var user = userService.getUserByUsername(username);
        return UserResponse.from(user);
    }

    @GetMapping("/me")
    public UserResponse getCurrentUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        assert authentication != null;  // It will never go there, but it's good to not trust oneself
        User currentUser = (User) authentication.getPrincipal();
        assert currentUser != null;  // Same here

        return UserResponse.from(currentUser);
    }

    @PutMapping("/me")
    public UserResponse updateCurrentUser(
            @Valid @RequestBody final UpdateUserRequest request,
            @AuthenticationPrincipal final User currentUser
    ) {
        return UserResponse.from(userService.changeNickname(currentUser.getId(), request.nickname()));
    }

    /// Returns a new token, which must replace the one the user had
    @PutMapping("/me/password")
    public AuthResponse changePassword(
            @Valid @RequestBody final ChangePasswordRequest request,
            @AuthenticationPrincipal final User currentUser
    ) {
        return authService.changePassword(currentUser.getId(), request);
    }
}
