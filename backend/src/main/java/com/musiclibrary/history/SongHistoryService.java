package com.musiclibrary.history;

import com.musiclibrary.auth.Role;
import com.musiclibrary.auth.User;
import com.musiclibrary.common.exception.ResourceNotFoundException;
import com.musiclibrary.history.dto.SongHistoryResponse;
import com.musiclibrary.song.Song;
import com.musiclibrary.song.SongRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SongHistoryService {

    private final SongHistoryRepository historyRepository;
    private final SongRepository songRepository;

    @Transactional
    public void record(Long songId, User user) {
        Song song = songRepository.findById(songId)
                .orElseThrow(() -> new ResourceNotFoundException("Song", songId));
        historyRepository.save(SongHistory.builder().user(user).song(song).build());
    }

    public List<SongHistoryResponse> getRecent(User user, int limit) {
        List<SongHistory> rows = user.getRole() == Role.MEMBER
                ? historyRepository.findRecentDistinctByUserIdInGroups(user.getId(), limit)
                : historyRepository.findRecentDistinctByUserId(user.getId(), limit);
        return rows.stream()
                .map(h -> new SongHistoryResponse(
                        h.getSong().getId(),
                        h.getSong().getTitle(),
                        h.getSong().getComposer(),
                        h.getSong().getKeySig(),
                        h.getSong().getCategory(),
                        h.getViewedAt()
                ))
                .toList();
    }
}
