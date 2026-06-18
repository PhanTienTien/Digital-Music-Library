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

  // Favorite state
  bool _isFavorited = false;
  bool _isFavoriteLoading = false;

  // Audio player state
  final _player = AudioPlayer();
  int? _playingId;     // attachment.id of the audio currently loaded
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
      songsApi.recordHistory(id); // fire-and-forget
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
    setState(() => _isFavorited = !wasOn); // optimistic update
    try {
      if (wasOn) {
        await songsApi.removeFavorite(_song!.id);
      } else {
        await songsApi.addFavorite(_song!.id);
      }
    } on Exception {
      if (mounted) setState(() => _isFavorited = wasOn); // revert
    } finally {
      if (mounted) setState(() => _isFavoriteLoading = false);
    }
  }

  Future<void> _tapAudio(Attachment a) async {
    // Same attachment: toggle pause/resume
    if (_playingId == a.id) {
      if (_playerState == PlayerState.playing) {
        await _player.pause();
      } else {
        await _player.resume();
      }
      return;
    }

    // Different attachment: stop current, download & play new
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

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_song == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Không tìm thấy bài nhạc.')));
    }

    final song = _song!;
    final pdfs = song.attachments.where((a) => a.isPdf).toList();
    final audios = song.attachments.where((a) => a.isAudio).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(song.title),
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
                    _isFavorited ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorited ? Colors.red : null,
                  ),
                  tooltip: _isFavorited ? 'Bỏ yêu thích' : 'Thêm yêu thích',
                  onPressed: _toggleFavorite,
                ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Metadata card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow('Tên bài', song.title),
                  if (song.composer != null) _InfoRow('Tác giả', song.composer!),
                  if (song.keySig != null) _InfoRow('Tông', song.keySig!),
                  if (song.category != null) _InfoRow('Thể loại', song.category!),
                  if (song.notes != null && song.notes!.isNotEmpty)
                    _InfoRow('Ghi chú', song.notes!),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // PDF section
          if (pdfs.isNotEmpty) ...[
            const Text('Bản nhạc PDF',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...pdfs.map((a) => _AttachmentTile(
                  attachment: a,
                  icon: Icons.picture_as_pdf,
                  iconColor: Colors.red,
                  onTap: () => Navigator.pushNamed(context, '/pdf-viewer', arguments: a),
                )),
            const SizedBox(height: 16),
          ],

          // Audio section
          if (audios.isNotEmpty) ...[
            const Text('Audio',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...audios.map((a) => _AudioTile(
                  attachment: a,
                  isActive: _playingId == a.id,
                  isDownloading: _isDownloading && _playingId == a.id,
                  playerState: _playingId == a.id ? _playerState : PlayerState.stopped,
                  position: _playingId == a.id ? _position : Duration.zero,
                  duration: _playingId == a.id ? _duration : Duration.zero,
                  formatDuration: _formatDuration,
                  onTap: () => _tapAudio(a),
                )),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(attachment.displayLabel),
        subtitle: attachment.fileSizeLabel.isNotEmpty
            ? Text(attachment.fileSizeLabel, style: const TextStyle(fontSize: 12))
            : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _AudioTile extends StatelessWidget {
  final Attachment attachment;
  final bool isActive;
  final bool isDownloading;
  final PlayerState playerState;
  final Duration position;
  final Duration duration;
  final String Function(Duration) formatDuration;
  final VoidCallback onTap;

  const _AudioTile({
    required this.attachment,
    required this.isActive,
    required this.isDownloading,
    required this.playerState,
    required this.position,
    required this.duration,
    required this.formatDuration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaying = playerState == PlayerState.playing;
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isActive ? cs.primaryContainer.withAlpha(80) : null,
      child: Column(
        children: [
          ListTile(
            leading: isDownloading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    isActive && isPlaying ? Icons.pause_circle : Icons.play_circle,
                    color: isActive ? cs.primary : Colors.green,
                    size: 32,
                  ),
            title: Text(attachment.displayLabel),
            subtitle: attachment.fileSizeLabel.isNotEmpty
                ? Text(attachment.fileSizeLabel, style: const TextStyle(fontSize: 12))
                : null,
            onTap: onTap,
          ),
          if (isActive && !isDownloading) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Row(
                children: [
                  Text(formatDuration(position),
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 2,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      ),
                      child: Slider(
                        value: duration.inMilliseconds > 0
                            ? position.inMilliseconds /
                                duration.inMilliseconds
                            : 0.0,
                        onChanged: null, // read-only for MVP
                      ),
                    ),
                  ),
                  Text(formatDuration(duration),
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
