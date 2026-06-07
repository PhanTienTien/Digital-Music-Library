package com.musiclibrary.song.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class SongRequest {
    @NotBlank(message = "Title is required")
    private String title;
    private String composer;
    private String keySig;
    private String category;
    private String notes;
}
