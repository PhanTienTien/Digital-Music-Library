package com.musiclibrary.group;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface GroupSongRepository extends JpaRepository<GroupSong, Long> {

    Optional<GroupSong> findByGroupIdAndSongId(Long groupId, Long songId);

    boolean existsByGroupIdAndSongId(Long groupId, Long songId);

    List<GroupSong> findByGroupIdOrderByAddedAtDesc(Long groupId);

    void deleteByGroupIdAndSongId(Long groupId, Long songId);
}
