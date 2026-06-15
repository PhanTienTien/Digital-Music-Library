package com.musiclibrary.auth;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.web.authentication.SimpleUrlAuthenticationSuccessHandler;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

// Does NOT depend on AuthService to avoid a circular bean dependency:
// AuthService → AuthenticationManager (SecurityConfig) → this handler → AuthService
@Component
@RequiredArgsConstructor
public class OAuth2AuthenticationSuccessHandler extends SimpleUrlAuthenticationSuccessHandler {

    private final UserRepository userRepository;
    private final JwtService jwtService;
    private final PasswordEncoder passwordEncoder;
    private final HttpCookieOAuth2AuthorizationRequestRepository cookieRepository;

    @Value("${app.oauth2.redirect-uri:http://localhost:5173/oauth2/callback}")
    private String redirectUri;

    @Override
    public void onAuthenticationSuccess(HttpServletRequest request, HttpServletResponse response,
                                        Authentication authentication) throws IOException {
        OAuth2User oauth2User = (OAuth2User) authentication.getPrincipal();

        String email    = oauth2User.getAttribute("email");
        String name     = oauth2User.getAttribute("name");
        String picture  = oauth2User.getAttribute("picture");

        User user = userRepository.findByEmail(email).orElseGet(() -> {
            User newUser = User.builder()
                    .email(email)
                    .fullName(name)
                    .avatarUrl(picture)
                    .password(passwordEncoder.encode(UUID.randomUUID().toString()))
                    .role(Role.ADMIN)
                    .build();
            return userRepository.save(newUser);
        });

        String token = jwtService.generateToken(user);

        cookieRepository.removeAuthorizationRequest(request, response);

        String targetUrl = redirectUri
                + "?token="  + URLEncoder.encode(token, StandardCharsets.UTF_8)
                + "&userId=" + user.getId()
                + "&email="  + URLEncoder.encode(email, StandardCharsets.UTF_8)
                + "&role="   + user.getRole().name();

        getRedirectStrategy().sendRedirect(request, response, targetUrl);
    }
}
