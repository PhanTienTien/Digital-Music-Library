import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/song.dart';

class SongsApi {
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
