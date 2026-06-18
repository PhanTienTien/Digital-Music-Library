import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/songs_api.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/song_tile.dart';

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
      if (reset) {
        _page = 0;
        _hasMore = true;
      }
      final result = await songsApi.getFavorites(page: _page);
      if (mounted) {
        setState(() {
          if (reset) {
            _songs = result.content;
          } else {
            _songs = [..._songs, ...result.content];
          }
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
                  EmptyState(
                    icon: Icons.favorite_outline,
                    title: 'Chưa có bài nhạc yêu thích',
                    message:
                        'Nhấn ♡ trên trang bài nhạc để lưu vào đây.',
                  ),
                ],
              )
            : ListView.separated(
                controller: _scrollCtrl,
                itemCount: _songs.length + (_hasMore ? 1 : 0),
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  indent: 68,
                  color: Theme.of(context).colorScheme.outline.withAlpha(40),
                ),
                itemBuilder: (context, i) {
                  if (i == _songs.length) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return SongTile(
                    song: _songs[i],
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/songs/detail',
                      arguments: _songs[i].id,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
