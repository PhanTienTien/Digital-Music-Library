package com.musiclibrary.group;

import com.musiclibrary.auth.User;
import com.musiclibrary.group.dto.GroupMemberResponse;
import com.musiclibrary.group.dto.GroupRequest;
import com.musiclibrary.group.dto.GroupResponse;
import com.musiclibrary.group.dto.JoinGroupRequest;
import com.musiclibrary.song.dto.SongResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/groups")
@RequiredArgsConstructor
public class GroupController {

    private final GroupService groupService;

    @GetMapping
    public ResponseEntity<List<GroupResponse>> listMyGroups(@AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(groupService.listMyGroups(currentUser));
    }

    @GetMapping("/{id}")
    public ResponseEntity<GroupResponse> findById(@PathVariable Long id,
                                                  @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(groupService.findById(id, currentUser));
    }

    @PostMapping
    public ResponseEntity<GroupResponse> create(@Valid @RequestBody GroupRequest request,
                                                @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.status(HttpStatus.CREATED).body(groupService.create(request, currentUser));
    }

    @PutMapping("/{id}")
    public ResponseEntity<GroupResponse> update(@PathVariable Long id,
                                                @Valid @RequestBody GroupRequest request,
                                                @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(groupService.update(id, request, currentUser));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id, @AuthenticationPrincipal User currentUser) {
        groupService.delete(id, currentUser);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/invite/regenerate")
    public ResponseEntity<GroupResponse> regenerateInviteCode(@PathVariable Long id,
                                                              @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(groupService.regenerateInviteCode(id, currentUser));
    }

    @PostMapping("/join")
    public ResponseEntity<GroupResponse> join(@Valid @RequestBody JoinGroupRequest request,
                                              @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(groupService.joinByInviteCode(request, currentUser));
    }

    @GetMapping("/{id}/members")
    public ResponseEntity<List<GroupMemberResponse>> listMembers(@PathVariable Long id,
                                                                 @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(groupService.listMembers(id, currentUser));
    }

    @DeleteMapping("/{id}/members/{userId}")
    public ResponseEntity<Void> removeMember(@PathVariable Long id, @PathVariable Long userId,
                                             @AuthenticationPrincipal User currentUser) {
        groupService.removeMember(id, userId, currentUser);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/members/{userId}/promote")
    public ResponseEntity<Void> promoteMember(@PathVariable Long id, @PathVariable Long userId,
                                              @AuthenticationPrincipal User currentUser) {
        groupService.promoteMember(id, userId, currentUser);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/{id}/songs")
    public ResponseEntity<List<SongResponse>> listGroupSongs(@PathVariable Long id,
                                                             @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(groupService.listGroupSongs(id, currentUser));
    }

    @PostMapping("/{id}/songs/{songId}")
    public ResponseEntity<SongResponse> addSong(@PathVariable Long id, @PathVariable Long songId,
                                                @AuthenticationPrincipal User currentUser) {
        return ResponseEntity.status(HttpStatus.CREATED).body(groupService.addSongToGroup(id, songId, currentUser));
    }

    @DeleteMapping("/{id}/songs/{songId}")
    public ResponseEntity<Void> removeSong(@PathVariable Long id, @PathVariable Long songId,
                                           @AuthenticationPrincipal User currentUser) {
        groupService.removeSongFromGroup(id, songId, currentUser);
        return ResponseEntity.noContent().build();
    }
}
