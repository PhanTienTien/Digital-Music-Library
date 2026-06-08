import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/songs_api.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';

class SongsScreen extends StatefulWidget {
  const SongsScreen({super.key});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {
  final _searchCtrl = TextEditingController();
  List<Song> _songs = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 0;
  String _query = '';

  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _load(reset: true);
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >=
              _scrollCtrl.position.maxScrollExtent - 200 &&
          !_isLoading &&
          _hasMore) {
        _load();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      if (reset) {
        _page = 0;
        _hasMore = true;
      }
      final result = await songsApi.getSongs(q: _query, page: _page);
      setState(() {
        if (reset) _songs = result.content;
        else _songs = [..._songs, ...result.content];
        _hasMore = _page + 1 < result.totalPages;
        _page++;
      });
    } on Exception catch (e) {
      if (e.toString().contains('401') && mounted) {
        context.read<AuthProvider>().logout();
        Navigator.pushReplacementNamed(context, '/login');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearch(String val) {
    _query = val;
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thư viện nhạc'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchBar(
              controller: _searchCtrl,
              hintText: 'Tìm bài hát...',
              leading: const Icon(Icons.search),
              trailing: [
                if (_searchCtrl.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchCtrl.clear();
                      _onSearch('');
                    },
                  ),
              ],
              onChanged: _onSearch,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _load(reset: true),
              child: _songs.isEmpty && !_isLoading
                  ? const Center(
                      child: Text(
                        'Không tìm thấy bài hát',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.separated(
                      controller: _scrollCtrl,
                      itemCount: _songs.length + (_hasMore ? 1 : 0),
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        if (i == _songs.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final song = _songs[i];
                        return ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.music_note, size: 18),
                          ),
                          title: Text(
                            song.title,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            [
                              if (song.composer != null) song.composer!,
                              if (song.keySig != null) 'Tông ${song.keySig}',
                              if (song.category != null) song.category!,
                            ].join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            '${song.attachments.length} file',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/songs/detail',
                            arguments: song.id,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
