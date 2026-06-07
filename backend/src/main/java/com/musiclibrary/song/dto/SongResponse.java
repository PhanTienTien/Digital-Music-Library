package com.musiclibrary.song.dto;

import com.musiclibrary.attachment.dto.AttachmentResponse;
import com.musiclibrary.song.Song;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Data
public class SongResponse {
    private Long id;
    private String title;
    private String composer;
    private String keySig;
    private String category;
    private String notes;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private List<AttachmentResponse> attachments;

    public static SongResponse from(Song song) {
        SongResponse r = new SongResponse();
        r.setId(song.getId());
        r.setTitle(song.getTitle());
        r.setComposer(song.getComposer());
        r.setKeySig(song.getKeySig());
        r.setCategory(song.getCategory());
        r.setNotes(song.getNotes());
        r.setCreatedAt(song.getCreatedAt());
        r.setUpdatedAt(song.getUpdatedAt());
        r.setAttachments(song.getAttachments().stream()
                .map(AttachmentResponse::from)
                .collect(Collectors.toList()));
        return r;
    }
}
