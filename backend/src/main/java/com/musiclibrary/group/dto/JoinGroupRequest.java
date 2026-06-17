package com.musiclibrary.group.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class JoinGroupRequest {

    @NotBlank(message = "Mã mời không được để trống")
    private String inviteCode;
}
