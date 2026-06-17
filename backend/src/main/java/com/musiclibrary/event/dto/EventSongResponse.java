package com.musiclibrary.event.dto;

import com.musiclibrary.event.EventSong;
import lombok.Data;

@Data
public class EventSongResponse {

    private Long id;
    private Long songId;
    private String songTitle;
    private String songComposer;
    private String section;
    private Integer position;

    public static EventSongResponse from(EventSong es) {
        EventSongResponse r = new EventSongResponse();
        r.setId(es.getId());
        r.setSongId(es.getSong().getId());
        r.setSongTitle(es.getSong().getTitle());
        r.setSongComposer(es.getSong().getComposer());
        r.setSection(es.getSection());
        r.setPosition(es.getPosition());
        return r;
    }
}
