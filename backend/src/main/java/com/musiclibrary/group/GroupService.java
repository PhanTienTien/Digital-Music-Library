package com.musiclibrary.group;

import com.musiclibrary.auth.Role;
import com.musiclibrary.auth.User;
import com.musiclibrary.common.exception.ResourceNotFoundException;
import com.musiclibrary.group.dto.GroupMemberResponse;
import com.musiclibrary.group.dto.GroupRequest;
import com.musiclibrary.group.dto.GroupResponse;
import com.musiclibrary.group.dto.JoinGroupRequest;
import com.musiclibrary.song.Song;
import com.musiclibrary.song.SongRepository;
import com.musiclibrary.song.dto.SongResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class GroupService {

    private static final String INVITE_CODE_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final int INVITE_CODE_LENGTH = 8;
    private static final SecureRandom RANDOM = new SecureRandom();

    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final GroupSongRepository groupSongRepository;
    private final SongRepository songRepository;

    public List<GroupResponse> listMyGroups(User currentUser) {
        if (currentUser.getRole() == Role.ADMIN) {
            return groupRepository.findAll().stream()
                    .map(g -> GroupResponse.from(g, resolveMyRole(g.getId(), currentUser)))
                    .collect(Collectors.toList());
        }
        return groupRepository.findAllByMemberUserId(currentUser.getId()).stream()
                .map(g -> GroupResponse.from(g, resolveMyRole(g.getId(), currentUser)))
                .collect(Collectors.toList());
    }

    public GroupResponse findById(Long groupId, User currentUser) {
        Group group = getGroup(groupId);
        requireMember(groupId, currentUser);
        return GroupResponse.from(group, resolveMyRole(groupId, currentUser));
    }

    @Transactional
    public GroupResponse create(GroupRequest request, User currentUser) {
        if (currentUser.getRole() != Role.ADMIN) {
            throw new AccessDeniedException("Chỉ admin mới có thể tạo nhóm");
        }
        Group group = Group.builder()
                .name(request.getName())
                .inviteCode(generateUniqueInviteCode())
                .createdBy(currentUser)
                .build();
        group = groupRepository.save(group);

        GroupMember adminMember = GroupMember.builder()
                .group(group)
                .user(currentUser)
                .role(GroupRole.ADMIN)
                .build();
        groupMemberRepository.save(adminMember);
        group.getMembers().add(adminMember);

        return GroupResponse.from(group, GroupRole.ADMIN);
    }

    @Transactional
    public GroupResponse update(Long groupId, GroupRequest request, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Group group = getGroup(groupId);
        group.setName(request.getName());
        return GroupResponse.from(groupRepository.save(group), resolveMyRole(groupId, currentUser));
    }

    @Transactional
    public void delete(Long groupId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Group group = getGroup(groupId);
        groupRepository.delete(group);
    }

    @Transactional
    public GroupResponse regenerateInviteCode(Long groupId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Group group = getGroup(groupId);
        group.setInviteCode(generateUniqueInviteCode());
        return GroupResponse.from(groupRepository.save(group), resolveMyRole(groupId, currentUser));
    }

    @Transactional
    public GroupResponse joinByInviteCode(JoinGroupRequest request, User currentUser) {
        Group group = groupRepository.findByInviteCode(request.getInviteCode().trim().toUpperCase())
                .orElseThrow(() -> new IllegalArgumentException("Mã mời không hợp lệ: " + request.getInviteCode()));

        if (groupMemberRepository.existsByGroupIdAndUserId(group.getId(), currentUser.getId())) {
            throw new IllegalArgumentException("Bạn đã là thành viên của nhóm này");
        }

        GroupMember member = GroupMember.builder()
                .group(group)
                .user(currentUser)
                .role(GroupRole.MEMBER)
                .build();
        groupMemberRepository.save(member);
        group.getMembers().add(member);

        return GroupResponse.from(group, GroupRole.MEMBER);
    }

    public List<GroupMemberResponse> listMembers(Long groupId, User currentUser) {
        requireMember(groupId, currentUser);
        return groupMemberRepository.findByGroupIdOrderByJoinedAt(groupId).stream()
                .map(GroupMemberResponse::from)
                .collect(Collectors.toList());
    }

    @Transactional
    public void removeMember(Long groupId, Long userId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        GroupMember member = groupMemberRepository.findByGroupIdAndUserId(groupId, userId)
                .orElseThrow(() -> new ResourceNotFoundException("GroupMember", userId));
        // Prevent removing the last admin
        if (member.getRole() == GroupRole.ADMIN) {
            long adminCount = groupMemberRepository.findByGroupIdOrderByJoinedAt(groupId).stream()
                    .filter(m -> m.getRole() == GroupRole.ADMIN)
                    .count();
            if (adminCount <= 1) {
                throw new IllegalArgumentException("Không thể xóa admin cuối cùng của nhóm");
            }
        }
        groupMemberRepository.delete(member);
    }

    @Transactional
    public void promoteMember(Long groupId, Long userId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        GroupMember member = groupMemberRepository.findByGroupIdAndUserId(groupId, userId)
                .orElseThrow(() -> new ResourceNotFoundException("GroupMember", userId));
        member.setRole(GroupRole.ADMIN);
        groupMemberRepository.save(member);
    }

    public List<SongResponse> listGroupSongs(Long groupId, User currentUser) {
        requireMember(groupId, currentUser);
        return groupSongRepository.findByGroupIdOrderByAddedAtDesc(groupId).stream()
                .map(gs -> SongResponse.from(gs.getSong()))
                .collect(Collectors.toList());
    }

    @Transactional
    public SongResponse addSongToGroup(Long groupId, Long songId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        Group group = getGroup(groupId);
        Song song = songRepository.findById(songId)
                .orElseThrow(() -> new ResourceNotFoundException("Song", songId));

        if (groupSongRepository.existsByGroupIdAndSongId(groupId, songId)) {
            throw new IllegalArgumentException("Bài hát đã có trong thư viện nhóm");
        }

        GroupSong groupSong = GroupSong.builder()
                .group(group)
                .song(song)
                .addedBy(currentUser)
                .build();
        groupSongRepository.save(groupSong);
        return SongResponse.from(song);
    }

    @Transactional
    public void removeSongFromGroup(Long groupId, Long songId, User currentUser) {
        requireGroupAdmin(groupId, currentUser);
        if (!groupSongRepository.existsByGroupIdAndSongId(groupId, songId)) {
            throw new ResourceNotFoundException("GroupSong", songId);
        }
        groupSongRepository.deleteByGroupIdAndSongId(groupId, songId);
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

    private GroupRole resolveMyRole(Long groupId, User user) {
        return groupMemberRepository.findByGroupIdAndUserId(groupId, user.getId())
                .map(GroupMember::getRole)
                .orElse(null);
    }

    private Group getGroup(Long groupId) {
        return groupRepository.findById(groupId)
                .orElseThrow(() -> new ResourceNotFoundException("Group", groupId));
    }

    private String generateUniqueInviteCode() {
        String code;
        do {
            code = generateCode();
        } while (groupRepository.findByInviteCode(code).isPresent());
        return code;
    }

    private String generateCode() {
        StringBuilder sb = new StringBuilder(INVITE_CODE_LENGTH);
        for (int i = 0; i < INVITE_CODE_LENGTH; i++) {
            sb.append(INVITE_CODE_CHARS.charAt(RANDOM.nextInt(INVITE_CODE_CHARS.length())));
        }
        return sb.toString();
    }
}
