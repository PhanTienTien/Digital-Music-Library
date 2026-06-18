import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/song.dart';

class SongsApi {
  Future<bool> isFavorited(int songId) async {
    final res = await dio.get<Map<String, dynamic>>('/songs/$songId/favorite');
    return res.data!['favorited'] as bool;
  }

  Future<void> addFavorite(int songId) async {
    await dio.post('/songs/$songId/favorite');
  }

  Future<void> removeFavorite(int songId) async {
    await dio.delete('/songs/$songId/favorite');
  }

  // Returns FavoriteItemResponse items mapped to lightweight Song objects (no attachments)
  Future<SongPage> getFavorites({int page = 0, int size = 20}) async {
    final res = await dio.get<Map<String, dynamic>>(
      '/favorites',
      queryParameters: {'page': page, 'size': size},
    );
    final data = res.data!;
    final items = (data['content'] as List<dynamic>).map((e) {
      final m = e as Map<String, dynamic>;
      return Song(
        id: m['songId'] as int,
        title: m['title'] as String,
        composer: m['composer'] as String?,
        keySig: m['keySig'] as String?,
        category: m['category'] as String?,
        attachments: const [],
      );
    }).toList();
    return SongPage(
      content: items,
      totalElements: data['totalElements'] as int,
      totalPages: data['totalPages'] as int,
      page: (data['page'] as int?) ?? page,
    );
  }

  Future<SongPage> getSongs({
    String? q,
    String? key,
    String? category,
    int page = 0,
    int size = 20,
  }) async {
    final res = await dio.get('/songs', queryParameters: {
      if (q != null && q.isNotEmpty) 'q': q,
      if (key != null && key.isNotEmpty) 'key': key,
      if (category != null && category.isNotEmpty) 'category': category,
      'page': page,
      'size': size,
    });
    return SongPage.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Song> getById(int id) async {
    final res = await dio.get('/songs/$id');
    return Song.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> recordHistory(int songId) async {
    try {
      await dio.post('/songs/$songId/history');
    } catch (_) {
      // fire-and-forget — history recording failure should never surface to the user
    }
  }

  Future<List<Map<String, dynamic>>> getHistory({int limit = 50}) async {
    final res = await dio.get<List<dynamic>>(
      '/history',
      queryParameters: {'limit': limit},
    );
    return (res.data ?? []).cast<Map<String, dynamic>>();
  }

  // Tải bytes của file (PDF/MP3) — JWT được gắn tự động qua interceptor
  Future<Uint8List> downloadFile(String urlPath) async {
    // urlPath ví dụ: /api/files/songs/1/file.pdf
    // baseUrl là /api, nên cần tách phần sau /api
    final path = urlPath.replaceFirst('/api', '');
    final res = await dio.get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data!);
  }
}

final songsApi = SongsApi();
