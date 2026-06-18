package com.musiclibrary.auth.dto;

import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UpdateProfileRequest {

    @Size(max = 255, message = "Họ tên quá dài")
    private String fullName;

    @Size(min = 3, max = 50, message = "Tên đăng nhập từ 3–50 ký tự")
    private String username;
}
