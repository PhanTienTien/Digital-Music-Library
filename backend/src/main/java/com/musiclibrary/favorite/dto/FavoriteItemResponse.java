package com.musiclibrary.favorite.dto;

import java.time.LocalDateTime;

public record FavoriteItemResponse(
        Long songId,
        String title,
        String composer,
        String keySig,
        String category,
        LocalDateTime favoritedAt
) {}
