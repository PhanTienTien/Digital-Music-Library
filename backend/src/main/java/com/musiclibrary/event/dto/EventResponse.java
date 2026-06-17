package com.musiclibrary.event.dto;

import com.musiclibrary.event.Event;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Data
public class EventResponse {

    private Long id;
    private Long groupId;
    private String name;
    private LocalDate eventDate;
    private LocalDateTime createdAt;
    private List<EventSongResponse> songs;

    public static EventResponse from(Event event) {
        EventResponse r = new EventResponse();
        r.setId(event.getId());
        r.setGroupId(event.getGroup().getId());
        r.setName(event.getName());
        r.setEventDate(event.getEventDate());
        r.setCreatedAt(event.getCreatedAt());
        r.setSongs(event.getSongs().stream()
                .map(EventSongResponse::from)
                .collect(Collectors.toList()));
        return r;
    }
}
