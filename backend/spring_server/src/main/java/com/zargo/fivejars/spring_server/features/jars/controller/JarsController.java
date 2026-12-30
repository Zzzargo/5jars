package com.zargo.fivejars.spring_server.features.jars.controller;

import com.zargo.fivejars.spring_server.features.jars.dtos.JarRequest;
import com.zargo.fivejars.spring_server.features.jars.dtos.JarResponse;
import com.zargo.fivejars.spring_server.features.jars.dtos.MoneyOpRequest;
import com.zargo.fivejars.spring_server.features.jars.dtos.TransferRequest;
import com.zargo.fivejars.spring_server.features.jars.models.Jar;
import com.zargo.fivejars.spring_server.features.jars.services.JarsService;
import com.zargo.fivejars.spring_server.features.users.models.User;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@Slf4j
@RestController
@RequestMapping("/api/jars")
@RequiredArgsConstructor
public class JarsController {
    private final JarsService jarsService;

    @GetMapping
    public List<JarResponse> getMyAccounts() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        assert authentication != null;
        User currentUser = (User) authentication.getPrincipal();
        assert currentUser != null;

        return jarsService.getJars(currentUser.getId()).stream()
                .map(Jar::toResponse)
                .toList();
    }

    @PostMapping
    public ResponseEntity<JarResponse> createJar(
            @Valid @RequestBody JarRequest request,
            @AuthenticationPrincipal User currentUser
    ) {
        final Jar newJar = jarsService.createJar(request, currentUser);

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(Jar.toResponse(newJar));
    }

    @PutMapping("/{id}")
    public ResponseEntity<JarResponse> updateJar(
            @PathVariable UUID id,
            @Valid @RequestBody JarRequest request,
            @AuthenticationPrincipal User currentUser
    ) {
        Jar jar = jarsService.updateJar(id, currentUser, request);
        return ResponseEntity.status(HttpStatus.OK)
                .body(Jar.toResponse(jar));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteJar(
            @PathVariable UUID id,
            @AuthenticationPrincipal User currentUser
    ) {
        jarsService.deleteJar(id, currentUser);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/income")
    public ResponseEntity<List<JarResponse>> distributeIncome(
            @Valid @RequestBody MoneyOpRequest request,
            @AuthenticationPrincipal User currentUser
            ) {
        log.info("User {} distributing income: {}", currentUser.getUsername(), request.amount());
        List<Jar> updatedJars = jarsService.distributeIncome(currentUser, request);
        return ResponseEntity.status(HttpStatus.OK)
                .body(
                        updatedJars.stream()
                                .map(Jar::toResponse)
                                .toList()
                );
    }

    @PostMapping("/{id}/deposit")
    public ResponseEntity<JarResponse> deposit(
            @PathVariable UUID id,
            @Valid @RequestBody MoneyOpRequest request,
            @AuthenticationPrincipal User currentUser
    ) {
        Jar jar = jarsService.deposit(id, currentUser, request);
        return ResponseEntity.status(HttpStatus.OK)
                .body(Jar.toResponse(jar));
    }

    @PostMapping("/{id}/withdraw")
    public ResponseEntity<JarResponse> withdraw(
            @PathVariable UUID id,
            @Valid @RequestBody MoneyOpRequest request,
            @AuthenticationPrincipal User currentUser
    ) {
        Jar jar = jarsService.withdraw(id, currentUser, request);
        return ResponseEntity.status(HttpStatus.OK)
                .body(Jar.toResponse(jar));
    }

    /// Moves money from the jar in the path to the one in the body. Returns both, in this order
    @PostMapping("/{id}/transfer")
    public ResponseEntity<List<JarResponse>> transfer(
            @PathVariable UUID id,
            @Valid @RequestBody TransferRequest request,
            @AuthenticationPrincipal User currentUser
    ) {
        List<Jar> updatedJars = jarsService.transfer(id, currentUser, request);
        return ResponseEntity.status(HttpStatus.OK)
                .body(
                        updatedJars.stream()
                                .map(Jar::toResponse)
                                .toList()
                );
    }
}
