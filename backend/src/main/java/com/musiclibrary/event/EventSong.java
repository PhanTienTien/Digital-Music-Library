package com.musiclibrary.event;

import com.musiclibrary.song.Song;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "event_songs")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class EventSong {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "event_id", nullable = false)
    private Event event;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "song_id", nullable = false)
    private Song song;

    // e.g. 'Ca nhập lễ', 'Đáp ca', 'Dâng lễ', 'Hiệp lễ', 'Kết lễ'
    @Column(nullable = false, length = 100)
    private String section;

    @Column(nullable = false)
    private Integer position;
}
