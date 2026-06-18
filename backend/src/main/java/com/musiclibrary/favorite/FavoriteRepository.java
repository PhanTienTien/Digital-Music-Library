package com.musiclibrary.favorite;

import com.musiclibrary.group.GroupMember;
import com.musiclibrary.group.GroupSong;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

public interface FavoriteRepository extends JpaRepository<Favorite, Long> {

    boolean existsByUserIdAndSongId(Long userId, Long songId);

    Optional<Favorite> findByUserIdAndSongId(Long userId, Long songId);

    @Transactional
    void deleteByUserIdAndSongId(Long userId, Long songId);

    Page<Favorite> findByUserIdOrderByCreatedAtDesc(Long userId, Pageable pageable);

    @Query("""
            SELECT f FROM Favorite f
            WHERE f.user.id = :userId
              AND EXISTS (
                  SELECT gs FROM GroupSong gs JOIN GroupMember gm ON gm.group = gs.group
                  WHERE gs.song = f.song AND gm.user.id = :userId
              )
            ORDER BY f.createdAt DESC
            """)
    Page<Favorite> findByUserIdInGroupsOrderByCreatedAtDesc(@Param("userId") Long userId, Pageable pageable);
}
