package com.musiclibrary.auth.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

@Data
@AllArgsConstructor
public class AuthResponse {
    private String token;
    private Long userId;
    private String email;     // set for web admin / Google users; null for mobile members
    private String username;  // set for mobile members; null for web admin users
    private String role;
}
