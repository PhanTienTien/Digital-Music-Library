package com.musiclibrary.auth;

import com.musiclibrary.auth.dto.ChangePasswordRequest;
import com.musiclibrary.auth.dto.UpdateProfileRequest;
import com.musiclibrary.auth.dto.UserResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ProfileService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public UserResponse getProfile(User user) {
        return toResponse(user);
    }

    @Transactional
    public UserResponse updateProfile(User user, UpdateProfileRequest req) {
        if (req.getUsername() != null) {
            String newUsername = req.getUsername().trim();
            if (!newUsername.equals(user.getUsername())) {
                if (userRepository.existsByUsername(newUsername)) {
                    throw new IllegalArgumentException("Tên đăng nhập đã được sử dụng");
                }
                user.setUsername(newUsername.isEmpty() ? null : newUsername);
            }
        }
        if (req.getFullName() != null) {
            String trimmed = req.getFullName().trim();
            user.setFullName(trimmed.isEmpty() ? null : trimmed);
        }
        userRepository.save(user);
        return toResponse(user);
    }

    @Transactional
    public void changePassword(User user, ChangePasswordRequest req) {
        if (!passwordEncoder.matches(req.getCurrentPassword(), user.getPassword())) {
            throw new IllegalArgumentException("Mật khẩu hiện tại không đúng");
        }
        user.setPassword(passwordEncoder.encode(req.getNewPassword()));
        userRepository.save(user);
    }

    private UserResponse toResponse(User user) {
        return new UserResponse(
                user.getId(),
                user.getEmail(),
                user.getUsername(),
                user.getFullName(),
                user.getRole().name(),
                user.getCreatedAt()
        );
    }
}
