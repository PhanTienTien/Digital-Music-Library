package com.musiclibrary.auth;

import com.musiclibrary.auth.dto.AuthResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.web.authentication.SimpleUrlAuthenticationSuccessHandler;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@Component
@RequiredArgsConstructor
public class OAuth2AuthenticationSuccessHandler extends SimpleUrlAuthenticationSuccessHandler {

    private final AuthService authService;
    private final HttpCookieOAuth2AuthorizationRequestRepository cookieRepository;

    @Value("${app.oauth2.redirect-uri:http://localhost:5173/oauth2/callback}")
    private String redirectUri;

    @Override
    public void onAuthenticationSuccess(HttpServletRequest request, HttpServletResponse response,
                                        Authentication authentication) throws IOException {
        OAuth2User oauth2User = (OAuth2User) authentication.getPrincipal();

        String email = oauth2User.getAttribute("email");
        String name = oauth2User.getAttribute("name");
        String picture = oauth2User.getAttribute("picture");

        AuthResponse auth = authService.handleGoogleUser(email, name, picture);

        cookieRepository.removeAuthorizationRequest(request, response);

        String targetUrl = redirectUri
                + "?token=" + URLEncoder.encode(auth.getToken(), StandardCharsets.UTF_8)
                + "&userId=" + auth.getUserId()
                + "&email=" + URLEncoder.encode(email, StandardCharsets.UTF_8)
                + "&role=" + auth.getRole();

        getRedirectStrategy().sendRedirect(request, response, targetUrl);
    }
}
