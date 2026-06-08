package com.musiclibrary.attachment;

import com.musiclibrary.attachment.dto.AttachmentResponse;
import com.musiclibrary.common.exception.ResourceNotFoundException;
import com.musiclibrary.common.exception.StorageException;
import com.musiclibrary.song.Song;
import com.musiclibrary.song.SongRepository;
import com.musiclibrary.storage.FileStorageService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class AttachmentService {

    private static final List<String> ALLOWED_MIME_TYPES = List.of(
            "application/pdf", "audio/mpeg", "audio/mp3", "audio/x-mpeg-3", "audio/x-mp3"
    );

    private final AttachmentRepository attachmentRepository;
    private final SongRepository songRepository;
    private final FileStorageService storageService;

    @Transactional
    public AttachmentResponse upload(Long songId, MultipartFile file, String type, String label) {
        Song song = songRepository.findById(songId)
                .orElseThrow(() -> new ResourceNotFoundException("Song", songId));

        String contentType = file.getContentType();
        boolean allowed = contentType != null
                && (ALLOWED_MIME_TYPES.contains(contentType) || contentType.startsWith("audio/"));
        if (!allowed) {
            throw new IllegalArgumentException("Unsupported file type. Allowed: PDF, MP3");
        }

        AttachmentType attachmentType;
        try {
            attachmentType = AttachmentType.valueOf(type);
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Invalid attachment type: " + type
                    + ". Allowed: PDF_SCORE, PDF_PART, AUDIO_MP3");
        }

        String filePath;
        try {
            filePath = storageService.upload(file, "songs/" + songId);
        } catch (IOException e) {
            throw new StorageException("Failed to store file: " + file.getOriginalFilename(), e);
        }

        Attachment attachment = Attachment.builder()
                .song(song)
                .type(attachmentType)
                .label(label)
                .filePath(filePath)
                .fileSize(file.getSize())
                .build();

        return AttachmentResponse.from(attachmentRepository.save(attachment));
    }

    @Transactional
    public void delete(Long id) {
        Attachment attachment = attachmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Attachment", id));
        try {
            storageService.delete(attachment.getFilePath());
        } catch (IOException e) {
            log.warn("Could not delete file {}: {}", attachment.getFilePath(), e.getMessage());
        }
        attachmentRepository.delete(attachment);
    }
}
