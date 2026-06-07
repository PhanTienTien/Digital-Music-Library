package com.musiclibrary.attachment.dto;

import com.musiclibrary.attachment.Attachment;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class AttachmentResponse {
    private Long id;
    private String type;
    private String label;
    private String url;
    private Long fileSize;
    private LocalDateTime createdAt;

    public static AttachmentResponse from(Attachment a) {
        AttachmentResponse r = new AttachmentResponse();
        r.setId(a.getId());
        r.setType(a.getType().name());
        r.setLabel(a.getLabel());
        r.setUrl("/api/files/" + a.getFilePath());
        r.setFileSize(a.getFileSize());
        r.setCreatedAt(a.getCreatedAt());
        return r;
    }
}
