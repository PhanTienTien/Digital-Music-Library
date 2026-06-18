import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../api/songs_api.dart';
import '../models/attachment.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';

class SongDetailScreen extends StatefulWidget {
  const SongDetailScreen({super.key});

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  Song? _song;
  bool _isLoading = true;

  bool _isFavorited = false;
  bool _isFavoriteLoading = false;

  final _player = AudioPlayer();
  int? _playingId;
  bool _isDownloading = false;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<Duration>? _positionSub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_song == null) {
      final id = ModalRoute.of(context)!.settings.arguments as int;
      _loadSong(id);
    }
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _durationSub?.cancel();
    _positionSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadSong(int id) async {
    try {
      final song = await songsApi.getById(id);
      final favorited = await songsApi.isFavorited(id);
      songsApi.recordHistory(id);
      if (mounted) {
        setState(() {
          _song = song;
          _isFavorited = favorited;
          _isLoading = false;
        });
      }
    } on Exception catch (e) {
      if (!mounted) return;
      if (e.toString().contains('401')) {
        context.read<AuthProvider>().logout();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không tải được bài nhạc.')),
        );
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_song == null || _isFavoriteLoading) return;
    setState(() => _isFavoriteLoading = true);
    final wasOn = _isFavorited;
    setState(() => _isFavorited = !wasOn);
    try {
      if (wasOn) {
        await songsApi.removeFavorite(_song!.id);
      } else {
        await songsApi.addFavorite(_song!.id);
      }
    } on Exception {
      if (mounted) setState(() => _isFavorited = wasOn);
    } finally {
      if (mounted) setState(() => _isFavoriteLoading = false);
    }
  }

  Future<void> _tapAudio(Attachment a) async {
    if (_playingId == a.id) {
      if (_playerState == PlayerState.playing) {
        await _player.pause();
      } else {
        await _player.resume();
      }
      return;
    }

    await _player.stop();
    _stateSub?.cancel();
    _durationSub?.cancel();
    _positionSub?.cancel();

    setState(() {
      _isDownloading = true;
      _playingId = a.id;
      _playerState = PlayerState.stopped;
      _duration = Duration.zero;
      _position = Duration.zero;
    });

    try {
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/audio_${a.id}.mp3';
      final file = File(filePath);
      if (!await file.exists()) {
        final bytes = await songsApi.downloadFile(a.url);
        await file.writeAsBytes(bytes);
      }

      _stateSub = _player.onPlayerStateChanged.listen((s) {
        if (mounted) setState(() => _playerState = s);
      });
      _durationSub = _player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _duration = d);
      });
      _positionSub = _player.onPositionChanged.listen((p) {
        if (mounted) setState(() => _position = p);
      });

      await _player.play(DeviceFileSource(filePath));
    } on Exception {
      if (mounted) {
        setState(() { _isDownloading = false; _playingId = null; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể phát audio.')),
        );
        return;
      }
    }

    if (mounted) setState(() => _isDownloading = false);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()));
    }
    if (_song == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Không tìm thấy bài nhạc.')));
    }

    final song = _song!;
    final pdfs = song.attachments.where((a) => a.isPdf).toList();
    final audios = song.attachments.where((a) => a.isAudio).toList();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          song.title,
          style: const TextStyle(fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          _isFavoriteLoading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: Icon(
                    _isFavorited ? Icons.favorite_rounded : Icons.favorite_border,
                    color: _isFavorited ? Colors.red.shade400 : null,
                  ),
                  tooltip: _isFavorited ? 'Bỏ yêu thích' : 'Thêm yêu thích',
                  onPressed: _toggleFavorite,
                ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ── Hero section ────────────────────────────────────────────────
          _SongHero(song: song),

          const SizedBox(height: 16),

          // ── PDF section ─────────────────────────────────────────────────
          if (pdfs.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: _SectionHeader(
                icon: Icons.picture_as_pdf_rounded,
                title: 'Bản nhạc',
                count: pdfs.length,
                iconColor: Colors.red.shade400,
              ),
            ),
            ...pdfs.map((a) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _AttachmentTile(
                    attachment: a,
                    icon: Icons.picture_as_pdf_rounded,
                    iconColor: Colors.red.shade400,
                    onTap: () => Navigator.pushNamed(
                        context, '/pdf-viewer', arguments: a),
                  ),
                )),
            const SizedBox(height: 8),
          ],

          // ── Audio section ────────────────────────────────────────────────
          if (audios.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: _SectionHeader(
                icon: Icons.headphones_rounded,
                title: 'Audio',
                count: audios.length,
                iconColor: Colors.green.shade600,
              ),
            ),
            ...audios.map((a) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _AudioTile(
                    attachment: a,
                    isActive: _playingId == a.id,
                    isDownloading: _isDownloading && _playingId == a.id,
                    playerState:
                        _playingId == a.id ? _playerState : PlayerState.stopped,
                    position: _playingId == a.id ? _position : Duration.zero,
                    duration: _playingId == a.id ? _duration : Duration.zero,
                    fmt: _fmt,
                    onTap: () => _tapAudio(a),
                  ),
                )),
          ],

          if (pdfs.isEmpty && audios.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.attach_file_rounded,
                        size: 40, color: cs.onSurface.withAlpha(80)),
                    const SizedBox(height: 12),
                    Text(
                      'Chưa có file đính kèm',
                      style: TextStyle(color: cs.onSurface.withAlpha(140)),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Song hero section ──────────────────────────────────────────────────────────

class _SongHero extends StatelessWidget {
  final Song song;
  const _SongHero({required this.song});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasChips = song.keySig != null || song.category != null;

    return Container(
      color: cs.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            song.title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (song.composer != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.person_outline, size: 16,
                    color: cs.onSurface.withAlpha(140)),
                const SizedBox(width: 6),
                Text(
                  song.composer!,
                  style: TextStyle(
                      fontSize: 14, color: cs.onSurface.withAlpha(180)),
                ),
              ],
            ),
          ],
          if (hasChips) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (song.keySig != null)
                  _MetaChip(
                    label: 'Tông ${song.keySig}',
                    icon: Icons.music_note_rounded,
                    color: cs.primary,
                  ),
                if (song.category != null)
                  _MetaChip(
                    label: song.category!,
                    icon: Icons.label_outline,
                    color: cs.tertiary,
                  ),
              ],
            ),
          ],
          if (song.notes != null && song.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 16,
                      color: cs.onSurface.withAlpha(140)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      song.notes!,
                      style: TextStyle(
                          fontSize: 13, color: cs.onSurface.withAlpha(180)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _MetaChip({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ── Section header ─────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final Color iconColor;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$count',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

// ── Attachment tile ────────────────────────────────────────────────────────────

class _AttachmentTile extends StatelessWidget {
  final Attachment attachment;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _AttachmentTile({
    required this.attachment,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.surfaceContainerLow,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(25),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(attachment.displayLabel,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: attachment.fileSizeLabel.isNotEmpty
            ? Text(attachment.fileSizeLabel,
                style: const TextStyle(fontSize: 12))
            : null,
        trailing: Icon(Icons.open_in_new_rounded,
            size: 18, color: cs.onSurface.withAlpha(120)),
        onTap: onTap,
      ),
    );
  }
}

// ── Audio tile ─────────────────────────────────────────────────────────────────

class _AudioTile extends StatelessWidget {
  final Attachment attachment;
  final bool isActive;
  final bool isDownloading;
  final PlayerState playerState;
  final Duration position;
  final Duration duration;
  final String Function(Duration) fmt;
  final VoidCallback onTap;

  const _AudioTile({
    required this.attachment,
    required this.isActive,
    required this.isDownloading,
    required this.playerState,
    required this.position,
    required this.duration,
    required this.fmt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaying = playerState == PlayerState.playing;
    final cs = Theme.of(context).colorScheme;

    return Card(
      color: isActive ? cs.primaryContainer.withAlpha(60) : cs.surfaceContainerLow,
      child: Column(
        children: [
          ListTile(
            leading: isDownloading
                ? SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: cs.primary),
                  )
                : Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isActive
                          ? cs.primary
                          : Colors.green.shade600,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isActive && isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
            title: Text(attachment.displayLabel,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: attachment.fileSizeLabel.isNotEmpty
                ? Text(attachment.fileSizeLabel,
                    style: const TextStyle(fontSize: 12))
                : null,
            onTap: onTap,
          ),
          if (isActive && !isDownloading)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Row(
                children: [
                  Text(fmt(position),
                      style: TextStyle(
                          fontSize: 11, color: cs.onSurface.withAlpha(140))),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 2,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 6),
                        activeTrackColor: cs.primary,
                        inactiveTrackColor: cs.primary.withAlpha(40),
                        thumbColor: cs.primary,
                        overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14),
                      ),
                      child: Slider(
                        value: duration.inMilliseconds > 0
                            ? position.inMilliseconds /
                                duration.inMilliseconds
                            : 0.0,
                        onChanged: null,
                      ),
                    ),
                  ),
                  Text(fmt(duration),
                      style: TextStyle(
                          fontSize: 11, color: cs.onSurface.withAlpha(140))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
