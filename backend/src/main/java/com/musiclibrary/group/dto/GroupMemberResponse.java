package com.musiclibrary.group.dto;

import com.musiclibrary.group.GroupMember;
import com.musiclibrary.group.GroupRole;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class GroupMemberResponse {

    private Long userId;
    private String fullName;
    private String email;
    private String username;
    private GroupRole groupRole;
    private LocalDateTime joinedAt;

    public static GroupMemberResponse from(GroupMember gm) {
        GroupMemberResponse r = new GroupMemberResponse();
        r.setUserId(gm.getUser().getId());
        r.setFullName(gm.getUser().getFullName());
        r.setEmail(gm.getUser().getEmail());
        r.setUsername(gm.getUser().getUsername());
        r.setGroupRole(gm.getRole());
        r.setJoinedAt(gm.getJoinedAt());
        return r;
    }
}
