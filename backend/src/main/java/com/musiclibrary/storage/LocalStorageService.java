package com.musiclibrary.storage;

import com.musiclibrary.common.exception.StorageException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

@Service
@ConditionalOnProperty(name = "app.storage.type", havingValue = "local", matchIfMissing = true)
public class LocalStorageService implements FileStorageService {

    @Value("${app.storage.upload-dir}")
    private String uploadDir;

    @Override
    public String upload(MultipartFile file, String directory) throws IOException {
        String original = file.getOriginalFilename() != null ? file.getOriginalFilename() : "file";
        String sanitized = original.replaceAll("[^a-zA-Z0-9._-]", "_");
        String filename = UUID.randomUUID() + "_" + sanitized;

        Path target = resolveAndValidate(directory + "/" + filename);
        Files.createDirectories(target.getParent());
        Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);

        return directory + "/" + filename;
    }

    @Override
    public InputStream download(String relativePath) throws IOException {
        return Files.newInputStream(resolveAndValidate(relativePath));
    }

    @Override
    public void delete(String relativePath) throws IOException {
        Files.deleteIfExists(resolveAndValidate(relativePath));
    }

    @Override
    public boolean exists(String relativePath) {
        try {
            return Files.exists(resolveAndValidate(relativePath));
        } catch (IOException e) {
            return false;
        }
    }

    private Path resolveAndValidate(String relativePath) throws IOException {
        Path base = Paths.get(uploadDir).toAbsolutePath().normalize();
        Path resolved = base.resolve(relativePath).normalize();
        if (!resolved.startsWith(base)) {
            throw new StorageException("Invalid path: " + relativePath, null);
        }
        return resolved;
    }
}
