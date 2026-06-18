package com.musiclibrary.favorite;

import com.musiclibrary.auth.User;
import com.musiclibrary.favorite.dto.FavoriteItemResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequiredArgsConstructor
public class FavoriteController {

    private final FavoriteService favoriteService;

    @PostMapping("/api/songs/{songId}/favorite")
    public ResponseEntity<Void> add(@PathVariable Long songId,
                                     @AuthenticationPrincipal User user) {
        favoriteService.add(songId, user);
        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/api/songs/{songId}/favorite")
    public ResponseEntity<Void> remove(@PathVariable Long songId,
                                        @AuthenticationPrincipal User user) {
        favoriteService.remove(songId, user);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/api/songs/{songId}/favorite")
    public ResponseEntity<Map<String, Boolean>> check(@PathVariable Long songId,
                                                       @AuthenticationPrincipal User user) {
        return ResponseEntity.ok(Map.of("favorited", favoriteService.isFavorited(songId, user)));
    }

    // Returns same shape as songs pagination so Flutter can reuse SongPage parser
    @GetMapping("/api/favorites")
    public ResponseEntity<Map<String, Object>> getFavorites(
            @AuthenticationPrincipal User user,
            @PageableDefault(size = 20) Pageable pageable) {
        Page<FavoriteItemResponse> result = favoriteService.getFavorites(user, pageable);
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("content", result.getContent());
        body.put("totalElements", result.getTotalElements());
        body.put("totalPages", result.getTotalPages());
        body.put("page", result.getNumber());
        body.put("size", result.getSize());
        return ResponseEntity.ok(body);
    }
}
