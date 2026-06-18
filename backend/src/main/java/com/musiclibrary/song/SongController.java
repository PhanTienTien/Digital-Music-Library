package com.musiclibrary.song;

import com.musiclibrary.auth.User;
import com.musiclibrary.song.dto.SongRequest;
import com.musiclibrary.song.dto.SongResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/songs")
@RequiredArgsConstructor
public class SongController {

    private final SongService songService;

    @GetMapping
    public ResponseEntity<Page<SongResponse>> search(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String key,
            @RequestParam(required = false) String category,
            @PageableDefault(size = 20, sort = "title") Pageable pageable,
            @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(songService.search(q, key, category, pageable, currentUser));
    }

    @GetMapping("/{id}")
    public ResponseEntity<SongResponse> findById(
            @PathVariable Long id,
            @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(songService.findById(id, currentUser));
    }

    @PostMapping
    public ResponseEntity<SongResponse> create(
            @Valid @RequestBody SongRequest request,
            @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.status(HttpStatus.CREATED).body(songService.create(request, currentUser));
    }

    @PutMapping("/{id}")
    public ResponseEntity<SongResponse> update(
            @PathVariable Long id,
            @Valid @RequestBody SongRequest request) {
        return ResponseEntity.ok(songService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        songService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
