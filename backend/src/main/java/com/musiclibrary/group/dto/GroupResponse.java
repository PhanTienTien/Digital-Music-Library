package com.musiclibrary.group.dto;

import com.musiclibrary.group.Group;
import com.musiclibrary.group.GroupRole;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class GroupResponse {

    private Long id;
    private String name;
    private String inviteCode;
    private Long createdById;
    private String createdByName;
    private LocalDateTime createdAt;
    private int memberCount;
    private GroupRole myRole; // null for system admins who are not group members

    public static GroupResponse from(Group group, GroupRole myRole) {
        GroupResponse r = new GroupResponse();
        r.setId(group.getId());
        r.setName(group.getName());
        r.setInviteCode(group.getInviteCode());
        r.setCreatedById(group.getCreatedBy().getId());
        r.setCreatedByName(group.getCreatedBy().getFullName());
        r.setCreatedAt(group.getCreatedAt());
        r.setMemberCount(group.getMembers().size());
        r.setMyRole(myRole);
        return r;
    }
}
