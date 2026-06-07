package com.musiclibrary.file;

import com.musiclibrary.storage.FileStorageService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.InputStreamResource;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;
import java.io.InputStream;

@RestController
@RequestMapping("/api/files")
@RequiredArgsConstructor
public class FileController {

    private final FileStorageService storageService;

    @GetMapping("/**")
    public ResponseEntity<InputStreamResource> serve(HttpServletRequest request) throws IOException {
        String uri = request.getRequestURI();
        String relativePath = uri.substring("/api/files/".length());

        InputStream stream = storageService.download(relativePath);
        MediaType mediaType = resolveMediaType(relativePath);
        String filename = extractFilename(relativePath);

        HttpHeaders headers = new HttpHeaders();
        boolean serveInline = MediaType.APPLICATION_PDF.equals(mediaType)
                || mediaType.toString().startsWith("audio/");
        ContentDisposition disposition = serveInline
                ? ContentDisposition.inline().filename(filename).build()
                : ContentDisposition.attachment().filename(filename).build();
        headers.setContentDisposition(disposition);

        return ResponseEntity.ok()
                .headers(headers)
                .contentType(mediaType)
                .body(new InputStreamResource(stream));
    }

    private MediaType resolveMediaType(String path) {
        String lower = path.toLowerCase();
        if (lower.endsWith(".pdf")) return MediaType.APPLICATION_PDF;
        if (lower.endsWith(".mp3")) return MediaType.parseMediaType("audio/mpeg");
        return MediaType.APPLICATION_OCTET_STREAM;
    }

    private String extractFilename(String path) {
        int idx = path.lastIndexOf('/');
        return idx >= 0 ? path.substring(idx + 1) : path;
    }
}
