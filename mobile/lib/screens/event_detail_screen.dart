import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/groups_api.dart';
import '../models/event.dart';
import '../providers/auth_provider.dart';

// Canonical liturgical section order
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
  bool _isLoading = true;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      _load(args['groupId'] as int, args['eventId'] as int);
    }
  }

  Future<void> _load(int groupId, int eventId) async {
    setState(() => _isLoading = true);
    try {
      final event = await groupsApi.getEvent(groupId, eventId);
      if (mounted) setState(() { _event = event; _isLoading = false; });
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không tìm thấy sự kiện.')),
      );
    }

    final event = _event!;

    // Group songs by section, preserve canonical order
    final Map<String, List<EventSong>> bySec = {};
    for (final s in event.songs) {
      bySec.putIfAbsent(s.section, () => []).add(s);
    }
    // Sort each section by position
    for (final list in bySec.values) {
      list.sort((a, b) => a.position.compareTo(b.position));
    }

    // Ordered section keys: canonical order first, then any extras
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
      body: event.songs.isEmpty
          ? const Center(
              child: Text(
                'Chưa có bài nhạc trong sự kiện này.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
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
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Text(
                            '${idx + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(song.songTitle),
                        subtitle: song.songComposer != null
                            ? Text(song.songComposer!)
                            : null,
                        trailing: const Icon(Icons.chevron_right),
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
