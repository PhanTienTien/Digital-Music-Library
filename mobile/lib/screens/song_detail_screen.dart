import 'package:flutter/material.dart';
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_song == null) {
      final id = ModalRoute.of(context)!.settings.arguments as int;
      _loadSong(id);
    }
  }

  Future<void> _loadSong(int id) async {
    try {
      final song = await songsApi.getById(id);
      if (mounted) setState(() { _song = song; _isLoading = false; });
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_song == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không tìm thấy bài nhạc.')),
      );
    }

    final song = _song!;
    final pdfs = song.attachments.where((a) => a.isPdf).toList();
    final audios = song.attachments.where((a) => a.isAudio).toList();

    return Scaffold(
      appBar: AppBar(title: Text(song.title)),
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
            const Text(
              'Bản nhạc PDF',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...pdfs.map((a) => _AttachmentTile(
                  attachment: a,
                  icon: Icons.picture_as_pdf,
                  iconColor: Colors.red,
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/pdf-viewer',
                    arguments: a,
                  ),
                )),
            const SizedBox(height: 16),
          ],

          // Audio section
          if (audios.isNotEmpty) ...[
            const Text(
              'Audio',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...audios.map((a) => _AttachmentTile(
                  attachment: a,
                  icon: Icons.audiotrack,
                  iconColor: Colors.green,
                  // Sprint 1: chưa có audio player — sẽ thêm ở Phase 2
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Audio player sẽ có trong bản cập nhật tới.'),
                    ),
                  ),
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
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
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
