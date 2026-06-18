package com.musiclibrary.history.dto;

import java.time.LocalDateTime;

public record SongHistoryResponse(
        Long songId,
        String title,
        String composer,
        String keySig,
        String category,
        LocalDateTime viewedAt
) {}
