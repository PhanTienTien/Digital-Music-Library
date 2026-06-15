package com.musiclibrary.auth.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class LoginRequest {
    // Accepts email (web admin) or username (mobile member)
    @NotBlank(message = "Vui lòng nhập email hoặc tên đăng nhập")
    private String username;

    @NotBlank(message = "Mật khẩu là bắt buộc")
    private String password;
}
