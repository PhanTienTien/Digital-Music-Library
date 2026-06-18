import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/songs_api.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/song_tile.dart';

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
  Timer? _debounce;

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
    _debounce?.cancel();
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
      if (!mounted) return;
      setState(() {
        if (reset) {
          _songs = result.content;
        } else {
          _songs = [..._songs, ...result.content];
        }
        _hasMore = _page + 1 < result.totalPages;
        _page++;
      });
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

  void _onSearch(String val) {
    _debounce?.cancel();
    _query = val;
    if (val.isEmpty) {
      _load(reset: true);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _load(reset: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thư viện nhạc'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: SearchBar(
              controller: _searchCtrl,
              hintText: 'Tìm bài hát, tác giả...',
              leading: const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(Icons.search),
              ),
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
              elevation: const WidgetStatePropertyAll(0),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _load(reset: true),
              child: _songs.isEmpty && !_isLoading
                  ? ListView(
                      children: [
                        EmptyState(
                          icon: _query.isNotEmpty
                              ? Icons.search_off_rounded
                              : Icons.music_off_rounded,
                          title: _query.isNotEmpty
                              ? 'Không tìm thấy bài hát'
                              : 'Chưa có bài nhạc nào',
                          message: _query.isNotEmpty
                              ? 'Thử tìm với từ khóa khác.'
                              : 'Liên hệ admin để được thêm vào nhóm.',
                        ),
                      ],
                    )
                  : ListView.separated(
                      controller: _scrollCtrl,
                      itemCount: _songs.length + (_hasMore ? 1 : 0),
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        indent: 68,
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withAlpha(40),
                      ),
                      itemBuilder: (context, i) {
                        if (i == _songs.length) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                                child: CircularProgressIndicator()),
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
          ),
        ],
      ),
    );
  }
}
