package com.musiclibrary.event.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class EventSongRequest {

    @NotNull(message = "songId là bắt buộc")
    private Long songId;

    @NotBlank(message = "section không được để trống")
    @Size(max = 100, message = "section tối đa 100 ký tự")
    private String section;

    // Optional: if omitted, appended at end of section
    private Integer position;
}
