package com.musiclibrary.favorite;

import com.musiclibrary.auth.Role;
import com.musiclibrary.auth.User;
import com.musiclibrary.common.exception.ResourceNotFoundException;
import com.musiclibrary.favorite.dto.FavoriteItemResponse;
import com.musiclibrary.group.GroupSongRepository;
import com.musiclibrary.song.Song;
import com.musiclibrary.song.SongRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class FavoriteService {

    private final FavoriteRepository favoriteRepository;
    private final SongRepository songRepository;
    private final GroupSongRepository groupSongRepository;

    public boolean isFavorited(Long songId, User user) {
        if (user.getRole() == Role.MEMBER && !groupSongRepository.existsBySongIdAndUserId(songId, user.getId())) {
            throw new ResourceNotFoundException("Song", songId);
        }
        return favoriteRepository.existsByUserIdAndSongId(user.getId(), songId);
    }

    @Transactional
    public void add(Long songId, User user) {
        if (user.getRole() == Role.MEMBER && !groupSongRepository.existsBySongIdAndUserId(songId, user.getId())) {
            throw new ResourceNotFoundException("Song", songId);
        }
        if (favoriteRepository.existsByUserIdAndSongId(user.getId(), songId)) return;
        Song song = songRepository.findById(songId)
                .orElseThrow(() -> new ResourceNotFoundException("Song", songId));
        favoriteRepository.save(Favorite.builder().user(user).song(song).build());
    }

    @Transactional
    public void remove(Long songId, User user) {
        favoriteRepository.deleteByUserIdAndSongId(user.getId(), songId);
    }

    public Page<FavoriteItemResponse> getFavorites(User user, Pageable pageable) {
        Page<Favorite> page = user.getRole() == Role.MEMBER
                ? favoriteRepository.findByUserIdInGroupsOrderByCreatedAtDesc(user.getId(), pageable)
                : favoriteRepository.findByUserIdOrderByCreatedAtDesc(user.getId(), pageable);
        return page.map(f -> new FavoriteItemResponse(
                f.getSong().getId(),
                f.getSong().getTitle(),
                f.getSong().getComposer(),
                f.getSong().getKeySig(),
                f.getSong().getCategory(),
                f.getCreatedAt()
        ));
    }
}
