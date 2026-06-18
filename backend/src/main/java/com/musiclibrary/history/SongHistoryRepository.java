package com.musiclibrary.history;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface SongHistoryRepository extends JpaRepository<SongHistory, Long> {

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

    // Variant for MEMBER role: only includes songs the user currently has access to via group membership.
    @Query(value = """
            SELECT h.* FROM song_history h
            INNER JOIN (
                SELECT song_id, MAX(viewed_at) AS last_viewed
                FROM song_history
                WHERE user_id = :userId
                GROUP BY song_id
            ) latest ON h.song_id = latest.song_id AND h.viewed_at = latest.last_viewed
            WHERE h.user_id = :userId
              AND h.song_id IN (
                  SELECT gs.song_id FROM group_songs gs
                  JOIN group_members gm ON gm.group_id = gs.group_id
                  WHERE gm.user_id = :userId
              )
            ORDER BY h.viewed_at DESC
            LIMIT :limit
            """, nativeQuery = true)
    List<SongHistory> findRecentDistinctByUserIdInGroups(@Param("userId") Long userId, @Param("limit") int limit);
}
