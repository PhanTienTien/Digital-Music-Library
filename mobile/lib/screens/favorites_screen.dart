import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/songs_api.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Song> _songs = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 0;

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
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      if (reset) { _page = 0; _hasMore = true; }
      final result = await songsApi.getFavorites(page: _page);
      if (mounted) {
        setState(() {
          if (reset) _songs = result.content;
          else _songs = [..._songs, ...result.content];
          _hasMore = _page + 1 < result.totalPages;
          _page++;
        });
      }
    } on Exception catch (e) {
      if (!mounted) return;
      if (e.toString().contains('401')) {
        context.read<AuthProvider>().logout();
        Navigator.pushReplacementNamed(context, '/login');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yêu thích')),
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: _songs.isEmpty && !_isLoading
            ? ListView(
                children: const [
                  Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.favorite_outline, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Chưa có bài nhạc yêu thích.\nNhấn ♡ trên bài nhạc để lưu lại.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
                    title: Text(song.title,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(
                      [
                        if (song.composer != null) song.composer!,
                        if (song.keySig != null) 'Tông ${song.keySig}',
                        if (song.category != null) song.category!,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/songs/detail',
                      arguments: song.id,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
