package com.musiclibrary.auth.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class RegisterRequest {

    // Required for all registrations (signup + admin-created accounts)
    @NotBlank(message = "Email là bắt buộc")
    @Email(message = "Email không hợp lệ")
    private String email;

    // Optional login alias — if provided, can be used instead of email at login
    @Size(min = 3, max = 50, message = "Tên đăng nhập từ 3–50 ký tự")
    @Pattern(regexp = "^[a-zA-Z0-9_]*$", message = "Tên đăng nhập chỉ dùng chữ, số và gạch dưới")
    private String username;

    @NotBlank(message = "Mật khẩu là bắt buộc")
    @Size(min = 6, message = "Mật khẩu ít nhất 6 ký tự")
    private String password;

    private String fullName;

    private String role; // "ADMIN" or "MEMBER" — used only for admin-created accounts
}
