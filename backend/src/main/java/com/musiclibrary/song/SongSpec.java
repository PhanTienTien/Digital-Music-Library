package com.musiclibrary.song;

import com.musiclibrary.group.GroupMember;
import com.musiclibrary.group.GroupSong;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.Subquery;
import org.springframework.data.jpa.domain.Specification;

public class SongSpec {

    public static Specification<Song> inUserGroups(Long userId) {
        return (root, query, cb) -> {
            query.distinct(true);
            Subquery<Long> sub = query.subquery(Long.class);
            var gs = sub.from(GroupSong.class);
            Join<?, GroupMember> gm = gs.join("group").join("members");
            sub.select(gs.get("song").get("id"))
               .where(cb.equal(gm.get("user").get("id"), userId));
            return root.get("id").in(sub);
        };
    }

    public static Specification<Song> hasQuery(String q) {
        return (root, query, cb) -> {
            if (q == null || q.isBlank()) return null;
            String pattern = "%" + q.toLowerCase() + "%";
            return cb.or(
                    cb.like(cb.lower(root.get("title")), pattern),
                    cb.like(cb.lower(root.get("composer")), pattern),
                    cb.like(cb.lower(root.get("category")), pattern)
            );
        };
    }

    public static Specification<Song> hasKeySig(String keySig) {
        return (root, query, cb) ->
                (keySig == null || keySig.isBlank()) ? null : cb.equal(root.get("keySig"), keySig);
    }

    public static Specification<Song> hasCategory(String category) {
        return (root, query, cb) ->
                (category == null || category.isBlank()) ? null :
                cb.like(cb.lower(root.get("category")), "%" + category.toLowerCase() + "%");
    }
}
