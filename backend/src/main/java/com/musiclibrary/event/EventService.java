package com.musiclibrary.event;

import com.musiclibrary.auth.Role;
import com.musiclibrary.auth.User;
import com.musiclibrary.common.exception.ResourceNotFoundException;
import com.musiclibrary.event.dto.EventRequest;
import com.musiclibrary.event.dto.EventResponse;
import com.musiclibrary.event.dto.EventSongRequest;
import com.musiclibrary.event.dto.EventSongResponse;
import com.musiclibrary.group.Group;
import com.musiclibrary.group.GroupMember;
import com.musiclibrary.group.GroupMemberRepository;
import com.musiclibrary.group.GroupRepository;
import com.musiclibrary.group.GroupRole;
import com.musiclibrary.song.Song;
import com.musiclibrary.song.SongRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EventService {

    private final EventRepository eventRepository;
    private final EventSongRepository eventSongRepository;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final SongRepository songRepository;

    public List<EventResponse> listByGroup(Long groupId, User currentUser) {
        requireMember(groupId, currentUser);
        return eventRepository.findByGroupIdOrderByEventDateAscCreatedAtAsc(groupId).stream()
                .map(EventResponse::from)
                .collect(Collectors.toList());
    }

    public EventResponse findById(Long groupId, Long eventId, User currentUser) {
        requireMember(groupId, currentUser);
        Event event = getEvent(eventId, groupId);
        return EventResponse.from(event);
    }

    @Transactional
    public EventResponse create(Long groupId, EventRequest request, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Group group = groupRepository.findById(groupId)
                .orElseThrow(() -> new ResourceNotFoundException("Group", groupId));

        Event event = Event.builder()
                .group(group)
                .name(request.getName())
                .eventDate(request.getEventDate())
                .createdBy(currentUser)
                .build();
        return EventResponse.from(eventRepository.save(event));
    }

    @Transactional
    public EventResponse update(Long groupId, Long eventId, EventRequest request, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Event event = getEvent(eventId, groupId);
        event.setName(request.getName());
        event.setEventDate(request.getEventDate());
        return EventResponse.from(eventRepository.save(event));
    }

    @Transactional
    public void delete(Long groupId, Long eventId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Event event = getEvent(eventId, groupId);
        eventRepository.delete(event);
    }

    @Transactional
    public EventSongResponse addSong(Long groupId, Long eventId, EventSongRequest request, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Event event = getEvent(eventId, groupId);
        Song song = songRepository.findById(request.getSongId())
                .orElseThrow(() -> new ResourceNotFoundException("Song", request.getSongId()));

        int position = request.getPosition() != null
                ? request.getPosition()
                : eventSongRepository.countByEventIdAndSection(eventId, request.getSection());

        EventSong eventSong = EventSong.builder()
                .event(event)
                .song(song)
                .section(request.getSection())
                .position(position)
                .build();
        return EventSongResponse.from(eventSongRepository.save(eventSong));
    }

    @Transactional
    public EventSongResponse updateSongPosition(Long groupId, Long eventId, Long eventSongId,
                                                EventSongRequest request, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        getEvent(eventId, groupId);
        EventSong es = eventSongRepository.findByIdAndEventId(eventSongId, eventId)
                .orElseThrow(() -> new ResourceNotFoundException("EventSong", eventSongId));

        if (request.getSection() != null) es.setSection(request.getSection());
        if (request.getPosition() != null) es.setPosition(request.getPosition());
        return EventSongResponse.from(eventSongRepository.save(es));
    }

    @Transactional
    public void removeSong(Long groupId, Long eventId, Long eventSongId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        getEvent(eventId, groupId);
        EventSong es = eventSongRepository.findByIdAndEventId(eventSongId, eventId)
                .orElseThrow(() -> new ResourceNotFoundException("EventSong", eventSongId));
        eventSongRepository.delete(es);
    }

    // Authorization helpers

    private void requireGroupAdmin(Long groupId, User user) {
        if (user.getRole() == Role.ADMIN) return;
        groupMemberRepository.findByGroupIdAndUserId(groupId, user.getId())
                .filter(m -> m.getRole() == GroupRole.ADMIN)
                .orElseThrow(() -> new AccessDeniedException("Bạn không có quyền quản trị nhóm này"));
    }

    private void requireMember(Long groupId, User user) {
        if (user.getRole() == Role.ADMIN) return;
        if (!groupMemberRepository.existsByGroupIdAndUserId(groupId, user.getId())) {
            throw new ResourceNotFoundException("Group", groupId);
        }
    }

    private Event getEvent(Long eventId, Long groupId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new ResourceNotFoundException("Event", eventId));
        if (!event.getGroup().getId().equals(groupId)) {
            throw new ResourceNotFoundException("Event", eventId);
        }
        return event;
    }
}
