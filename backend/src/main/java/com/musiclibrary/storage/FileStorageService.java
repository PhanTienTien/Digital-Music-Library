package com.musiclibrary.storage;

import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;

public interface FileStorageService {
    /**
     * Saves file and returns its relative path (e.g. "songs/1/score.pdf").
     * Store this relative path in DB — never the absolute path.
     */
    String upload(MultipartFile file, String directory) throws IOException;

    InputStream download(String relativePath) throws IOException;

    void delete(String relativePath) throws IOException;

    boolean exists(String relativePath);
}
