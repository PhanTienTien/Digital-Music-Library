package com.musiclibrary.history;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface SongHistoryRepository extends JpaRepository<SongHistory, Long> {

    // Returns the most recent entry per distinct song, ordered by viewedAt DESC.
    // Native SQL GROUP BY + MAX is the cleanest approach for this deduplication.
    @Query(value = """
            SELECT h.* FROM song_history h
            INNER JOIN (
                SELECT song_id, MAX(viewed_at) AS last_viewed
                FROM song_history
                WHERE user_id = :userId
                GROUP BY song_id
            ) latest ON h.song_id = latest.song_id AND h.viewed_at = latest.last_viewed
            WHERE h.user_id = :userId
            ORDER BY h.viewed_at DESC
            LIMIT :limit
            """, nativeQuery = true)
    List<SongHistory> findRecentDistinctByUserId(@Param("userId") Long userId, @Param("limit") int limit);
}
