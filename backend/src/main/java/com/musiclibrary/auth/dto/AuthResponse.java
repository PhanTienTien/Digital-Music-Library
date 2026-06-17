package com.musiclibrary.auth.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

@Data
@AllArgsConstructor
public class AuthResponse {
    private String token;
    private Long userId;
    private String email;     // always set — required for all accounts
    private String username;  // optional login alias; null if not set
    private String role;
}
