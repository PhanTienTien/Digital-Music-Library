package com.musiclibrary.group;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface GroupSongRepository extends JpaRepository<GroupSong, Long> {

    Optional<GroupSong> findByGroupIdAndSongId(Long groupId, Long songId);

    boolean existsByGroupIdAndSongId(Long groupId, Long songId);

    @org.springframework.data.jpa.repository.Query("""
        SELECT gs FROM GroupSong gs
        JOIN FETCH gs.song
        WHERE gs.group.id = :groupId
        ORDER BY gs.addedAt DESC
        """)
    List<GroupSong> findByGroupIdOrderByAddedAtDesc(
            @org.springframework.data.repository.query.Param("groupId") Long groupId);

    void deleteByGroupIdAndSongId(Long groupId, Long songId);

    @org.springframework.data.jpa.repository.Query("""
        SELECT COUNT(gs) > 0 FROM GroupSong gs
        JOIN GroupMember gm ON gm.group = gs.group
        WHERE gs.song.id = :songId AND gm.user.id = :userId
        """)
    boolean existsBySongIdAndUserId(@org.springframework.data.repository.query.Param("songId") Long songId,
                                    @org.springframework.data.repository.query.Param("userId") Long userId);
}
