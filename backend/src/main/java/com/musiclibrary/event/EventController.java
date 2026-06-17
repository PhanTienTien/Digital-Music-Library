package com.musiclibrary.event;

import com.musiclibrary.auth.User;
import com.musiclibrary.event.dto.EventRequest;
import com.musiclibrary.event.dto.EventResponse;
import com.musiclibrary.event.dto.EventSongRequest;
import com.musiclibrary.event.dto.EventSongResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/groups/{groupId}/events")
@RequiredArgsConstructor
public class EventController {

    private final EventService eventService;

    @GetMapping
    public ResponseEntity<List<EventResponse>> listEvents(@PathVariable Long groupId,
                                                          @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(eventService.listByGroup(groupId, currentUser));
    }

    @GetMapping("/{eventId}")
    public ResponseEntity<EventResponse> findById(@PathVariable Long groupId, @PathVariable Long eventId,
                                                  @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(eventService.findById(groupId, eventId, currentUser));
    }

    @PostMapping
    public ResponseEntity<EventResponse> create(@PathVariable Long groupId,
                                                @Valid @RequestBody EventRequest request,
                                                @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.status(HttpStatus.CREATED).body(eventService.create(groupId, request, currentUser));
    }

    @PutMapping("/{eventId}")
    public ResponseEntity<EventResponse> update(@PathVariable Long groupId, @PathVariable Long eventId,
                                                @Valid @RequestBody EventRequest request,
                                                @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(eventService.update(groupId, eventId, request, currentUser));
    }

    @DeleteMapping("/{eventId}")
    public ResponseEntity<Void> delete(@PathVariable Long groupId, @PathVariable Long eventId,
                                       @AuthenticationPrincipal User currentUser) {
        eventService.delete(groupId, eventId, currentUser);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{eventId}/songs")
    public ResponseEntity<EventSongResponse> addSong(@PathVariable Long groupId, @PathVariable Long eventId,
                                                     @Valid @RequestBody EventSongRequest request,
                                                     @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(eventService.addSong(groupId, eventId, request, currentUser));
    }

    @PutMapping("/{eventId}/songs/{eventSongId}")
    public ResponseEntity<EventSongResponse> updateSong(@PathVariable Long groupId, @PathVariable Long eventId,
                                                        @PathVariable Long eventSongId,
                                                        @RequestBody EventSongRequest request,
                                                        @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(eventService.updateSongPosition(groupId, eventId, eventSongId, request, currentUser));
    }

    @DeleteMapping("/{eventId}/songs/{eventSongId}")
    public ResponseEntity<Void> removeSong(@PathVariable Long groupId, @PathVariable Long eventId,
                                           @PathVariable Long eventSongId,
                                           @AuthenticationPrincipal User currentUser) {
        eventService.removeSong(groupId, eventId, eventSongId, currentUser);
        return ResponseEntity.noContent().build();
    }
}
