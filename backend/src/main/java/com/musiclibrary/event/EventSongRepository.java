package com.musiclibrary.event;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface EventSongRepository extends JpaRepository<EventSong, Long> {

    List<EventSong> findByEventIdOrderBySectionAscPositionAsc(Long eventId);

    Optional<EventSong> findByIdAndEventId(Long id, Long eventId);

    int countByEventIdAndSection(Long eventId, String section);
}
