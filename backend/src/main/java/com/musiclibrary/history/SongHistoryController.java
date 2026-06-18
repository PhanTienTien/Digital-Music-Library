package com.musiclibrary.history;

import com.musiclibrary.auth.User;
import com.musiclibrary.history.dto.SongHistoryResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequiredArgsConstructor
public class SongHistoryController {

    private final SongHistoryService historyService;

    @PostMapping("/api/songs/{songId}/history")
    public ResponseEntity<Void> record(@PathVariable Long songId,
                                       @AuthenticationPrincipal User user) {
        historyService.record(songId, user);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/api/history")
    public ResponseEntity<List<SongHistoryResponse>> getRecent(
            @RequestParam(defaultValue = "50") int limit,
            @AuthenticationPrincipal User user) {
        return ResponseEntity.ok(historyService.getRecent(user, Math.min(limit, 100)));
    }
}
