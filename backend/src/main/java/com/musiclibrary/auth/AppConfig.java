package com.musiclibrary.auth;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

// Defined separately from SecurityConfig to avoid a circular dependency:
// SecurityConfig → OAuth2AuthenticationSuccessHandler → PasswordEncoder → SecurityConfig
@Configuration
public class AppConfig {

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
