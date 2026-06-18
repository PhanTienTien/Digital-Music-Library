package com.musiclibrary.auth;

import com.musiclibrary.auth.dto.AuthResponse;
import com.musiclibrary.auth.dto.LoginRequest;
import com.musiclibrary.auth.dto.RegisterRequest;
import com.musiclibrary.auth.dto.UserResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;

    // Public self-registration for web admin panel — always creates ADMIN role
    public UserResponse signup(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new IllegalArgumentException("Email đã được sử dụng: " + request.getEmail());
        }
        User user = User.builder()
                .email(request.getEmail())
                .username(generateUniqueUsername(request.getEmail()))
                .password(passwordEncoder.encode(request.getPassword()))
                .fullName(request.getFullName())
                .role(Role.ADMIN)
                .build();
        userRepository.save(user);
        return toUserResponse(user);
    }

    // Public self-registration for mobile members — always creates MEMBER role
    public UserResponse registerMember(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new IllegalArgumentException("Email đã được sử dụng: " + request.getEmail());
        }
        User user = User.builder()
                .email(request.getEmail())
                .username(generateUniqueUsername(request.getEmail()))
                .password(passwordEncoder.encode(request.getPassword()))
                .fullName(request.getFullName())
                .role(Role.MEMBER)
                .build();
        userRepository.save(user);
        return toUserResponse(user);
    }

    private String generateUniqueUsername(String email) {
        String base = email.split("@")[0].replaceAll("[^a-zA-Z0-9._]", "_").toLowerCase();
        if (base.length() > 40) base = base.substring(0, 40);
        if (!userRepository.existsByUsername(base)) return base;
        java.util.Random rng = new java.util.Random();
        for (int i = 0; i < 20; i++) {
            String candidate = base + rng.nextInt(10000);
            if (!userRepository.existsByUsername(candidate)) return candidate;
        }
        return base + (System.currentTimeMillis() % 100000);
    }

    // Login with email OR username
    public AuthResponse login(LoginRequest request) {
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getUsername(), request.getPassword())
        );
        User user = userRepository.findByLoginIdentifier(request.getUsername())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
        return new AuthResponse(
                jwtService.generateToken(user),
                user.getId(),
                user.getEmail(),
                user.getUsername(),
                user.getRole().name()
        );
    }

    private UserResponse toUserResponse(User user) {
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
