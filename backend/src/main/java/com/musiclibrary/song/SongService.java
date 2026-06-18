package com.musiclibrary.song;

import com.musiclibrary.attachment.Attachment;
import com.musiclibrary.auth.Role;
import com.musiclibrary.auth.User;
import com.musiclibrary.common.exception.ResourceNotFoundException;
import com.musiclibrary.song.dto.SongRequest;
import com.musiclibrary.song.dto.SongResponse;
import com.musiclibrary.storage.FileStorageService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SongService {

    private final SongRepository songRepository;
    private final FileStorageService storageService;
    private final com.musiclibrary.group.GroupSongRepository groupSongRepository;

    public Page<SongResponse> search(String q, String keySig, String category, Pageable pageable, User currentUser) {
        Specification<Song> spec = Specification
                .where(SongSpec.hasQuery(q))
                .and(SongSpec.hasKeySig(keySig))
                .and(SongSpec.hasCategory(category));
        // MEMBER chỉ thấy bài trong nhóm họ tham gia; ADMIN thấy toàn bộ thư viện
        if (currentUser.getRole() == Role.MEMBER) {
            spec = spec.and(SongSpec.inUserGroups(currentUser.getId()));
        }
        return songRepository.findAll(spec, pageable).map(SongResponse::from);
    }

    public SongResponse findById(Long id, User currentUser) {
        Song song = songRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Song", id));
        if (currentUser.getRole() == Role.MEMBER
                && !groupSongRepository.existsBySongIdAndUserId(id, currentUser.getId())) {
            throw new ResourceNotFoundException("Song", id);
        }
        return SongResponse.from(song);
    }

    @Transactional
    public SongResponse create(SongRequest request, User currentUser) {
        Song song = Song.builder()
                .title(request.getTitle())
                .composer(request.getComposer())
                .keySig(request.getKeySig())
                .category(request.getCategory())
                .notes(request.getNotes())
                .createdBy(currentUser)
                .build();
        return SongResponse.from(songRepository.save(song));
    }

    @Transactional
    public SongResponse update(Long id, SongRequest request) {
        Song song = songRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Song", id));
        song.setTitle(request.getTitle());
        song.setComposer(request.getComposer());
        song.setKeySig(request.getKeySig());
        song.setCategory(request.getCategory());
        song.setNotes(request.getNotes());
        return SongResponse.from(songRepository.save(song));
    }

    @Transactional
    public void delete(Long id) {
        Song song = songRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Song", id));
        for (Attachment attachment : song.getAttachments()) {
            try {
                storageService.delete(attachment.getFilePath());
            } catch (Exception e) {
                log.warn("Could not delete file {}: {}", attachment.getFilePath(), e.getMessage());
            }
        }
        songRepository.delete(song);
    }
}
