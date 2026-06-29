package com.musiclibrary.event;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface EventRepository extends JpaRepository<Event, Long> {

    @Query("""
        SELECT DISTINCT e FROM Event e
        LEFT JOIN FETCH e.songs
        WHERE e.group.id = :groupId
        ORDER BY e.eventDate ASC NULLS LAST, e.createdAt ASC
        """)
    List<Event> findByGroupIdOrderByEventDateAscCreatedAtAsc(@Param("groupId") Long groupId);
}
