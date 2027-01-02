package com.zargo.fivejars.spring_server.features.users.services;

import com.zargo.fivejars.spring_server.features.audit.models.AuditAction;
import com.zargo.fivejars.spring_server.features.audit.services.AuditService;
import com.zargo.fivejars.spring_server.features.users.exceptions.UserNotFoundException;
import com.zargo.fivejars.spring_server.features.users.models.User;
import com.zargo.fivejars.spring_server.features.users.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserService {
    private final UserRepository userRepository;
    private final AuditService auditService;

    public User getUserByUsername(final String username) {
        return userRepository.findUserByUsername(username)
                .orElseThrow(() -> new UserNotFoundException(username));
    }

    public User getUserById(final UUID id) {
        return userRepository.findUserById(id)
                .orElseThrow(() ->  {
                    log.error("Attempted access to non-existent user UUID: {}", id);
                    return new UserNotFoundException();
                });
    }

    @Transactional
    public User changeNickname(final UUID id, final String nickname) {
        final User user = userRepository.findWithLockById(id).orElseThrow(UserNotFoundException::new);

        if (!user.getNickname().equals(nickname)) {
            user.setNickname(nickname);
            auditService.record(id, AuditAction.USER_NICKNAME_CHANGED, id, null, null);
        }

        return userRepository.save(user);
    }
}
