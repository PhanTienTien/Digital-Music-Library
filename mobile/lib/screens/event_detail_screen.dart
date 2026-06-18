import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/groups_api.dart';
import '../models/event.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';

const _sectionOrder = [
  'Ca nhập lễ',
  'Đáp ca',
  'Dâng lễ',
  'Hiệp lễ',
  'Kết lễ',
];

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  MusicEvent? _event;
  List<Song> _groupSongs = [];
  bool _isLoading = true;
  bool _loaded = false;
  late int _groupId;
  late int _eventId;
  bool _canManage = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      _groupId = args['groupId'] as int;
      _eventId = args['eventId'] as int;
      _canManage = args['canManage'] as bool? ?? false;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      if (_canManage) {
        final results = await Future.wait([
          groupsApi.getEvent(_groupId, _eventId),
          groupsApi.listGroupSongs(_groupId),
        ]);
        if (mounted) {
          setState(() {
            _event = results[0] as MusicEvent;
            _groupSongs = results[1] as List<Song>;
            _isLoading = false;
          });
        }
      } else {
        final event = await groupsApi.getEvent(_groupId, _eventId);
        if (mounted) setState(() { _event = event; _isLoading = false; });
      }
    } on Exception catch (e) {
      if (!mounted) return;
      if (e.toString().contains('401')) {
        context.read<AuthProvider>().logout();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải sự kiện.')),
        );
      }
    }
  }

  // ── Admin actions ──────────────────────────────────────────────────────────

  Future<void> _removeEventSong(EventSong es) async {
    try {
      await groupsApi.removeEventSong(_groupId, _event!.id, es.id);
      if (mounted) {
        setState(() {
          _event = MusicEvent(
            id: _event!.id,
            groupId: _event!.groupId,
            name: _event!.name,
            eventDate: _event!.eventDate,
            createdAt: _event!.createdAt,
            songs: _event!.songs.where((s) => s.id != es.id).toList(),
          );
        });
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Xóa bài thất bại.')));
      }
    }
  }

  Future<void> _addSongToSection(Song song, String section) async {
    try {
      await groupsApi.addSongToEvent(_groupId, _event!.id, song.id, section);
      // Reload to get updated list with server-assigned positions
      final updated = await groupsApi.getEvent(_groupId, _event!.id);
      if (mounted) setState(() => _event = updated);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Thêm bài thất bại.')));
      }
    }
  }

  Future<void> _showAddSongDialog() async {
    if (_groupSongs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thư viện nhóm chưa có bài nào. Thêm bài vào nhóm trước.')),
      );
      return;
    }

    String selectedSection = _sectionOrder.first;
    Song? selectedSong;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Thêm bài vào sự kiện'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Phần lễ:',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: selectedSection,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: _sectionOrder
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => selectedSection = v);
                  },
                ),
                const SizedBox(height: 12),
                const Text('Chọn bài hát:',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _groupSongs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final s = _groupSongs[i];
                      final isSelected = selectedSong?.id == s.id;
                      return ListTile(
                        dense: true,
                        selected: isSelected,
                        title: Text(s.title,
                            style: const TextStyle(fontSize: 14)),
                        subtitle: s.composer != null
                            ? Text(s.composer!,
                                style: const TextStyle(fontSize: 12))
                            : null,
                        trailing: isSelected
                            ? const Icon(Icons.check_circle,
                                color: Colors.green, size: 18)
                            : null,
                        onTap: () => setLocal(() => selectedSong = s),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy')),
            FilledButton(
              onPressed: selectedSong == null
                  ? null
                  : () {
                      Navigator.pop(ctx);
                      _addSongToSection(selectedSong!, selectedSection);
                    },
              child: const Text('Thêm'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_event == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Không tìm thấy sự kiện.')));
    }

    final event = _event!;

    // Group by section, sort by position within each section
    final Map<String, List<EventSong>> bySec = {};
    for (final s in event.songs) {
      bySec.putIfAbsent(s.section, () => []).add(s);
    }
    for (final list in bySec.values) {
      list.sort((a, b) => a.position.compareTo(b.position));
    }

    final sectionKeys = [
      ..._sectionOrder.where(bySec.containsKey),
      ...bySec.keys.where((k) => !_sectionOrder.contains(k)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.name),
            if (event.eventDate != null)
              Text(
                _formatDate(event.eventDate!),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              ),
          ],
        ),
      ),
      floatingActionButton: _canManage
          ? FloatingActionButton(
              onPressed: _showAddSongDialog,
              tooltip: 'Thêm bài nhạc',
              child: const Icon(Icons.add),
            )
          : null,
      body: event.songs.isEmpty
          ? Center(
              child: Text(
                _canManage
                    ? 'Chưa có bài nhạc.\nNhấn + để thêm bài vào phần lễ.'
                    : 'Chưa có bài nhạc trong sự kiện này.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: sectionKeys.length,
              itemBuilder: (context, si) {
                final section = sectionKeys[si];
                final songs = bySec[section]!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Text(
                        section,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    ...songs.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final song = entry.value;
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          child: Text(
                            '${idx + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(song.songTitle),
                        subtitle: song.songComposer != null
                            ? Text(song.songComposer!)
                            : null,
                        trailing: _canManage
                            ? IconButton(
                                icon: Icon(Icons.remove_circle_outline,
                                    size: 20,
                                    color: Colors.red.shade300),
                                tooltip: 'Xóa khỏi sự kiện',
                                onPressed: () => _removeEventSong(song),
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/songs/detail',
                          arguments: song.songId,
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
    );
  }

  String _formatDate(String iso) {
    final parts = iso.split('-');
    if (parts.length == 3) return '${parts[2]}/${parts[1]}/${parts[0]}';
    return iso;
  }
}
