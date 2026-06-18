package com.musiclibrary.favorite;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

public interface FavoriteRepository extends JpaRepository<Favorite, Long> {

    boolean existsByUserIdAndSongId(Long userId, Long songId);

    Optional<Favorite> findByUserIdAndSongId(Long userId, Long songId);

    @Transactional
    void deleteByUserIdAndSongId(Long userId, Long songId);

    Page<Favorite> findByUserIdOrderByCreatedAtDesc(Long userId, Pageable pageable);
}
