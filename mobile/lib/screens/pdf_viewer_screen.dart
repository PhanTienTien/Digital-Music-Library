import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfx/pdfx.dart';
import '../api/songs_api.dart';
import '../models/attachment.dart';

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({super.key});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  PdfController? _controller;
  bool _isLoading = true;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 0;
  bool _showOverlay = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _scheduleHide();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller == null) {
      final attachment =
          ModalRoute.of(context)!.settings.arguments as Attachment;
      _loadPdf(attachment);
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showOverlay = false);
    });
  }

  // Hiện overlay thoáng khi lật trang
  void _flashOverlay() {
    setState(() => _showOverlay = true);
    _scheduleHide();
  }

  // Double-tap để bật/tắt overlay cố định
  void _toggleOverlay() {
    setState(() => _showOverlay = !_showOverlay);
    if (_showOverlay) _scheduleHide();
  }

  Future<void> _loadPdf(Attachment attachment) async {
    try {
      final bytes = await songsApi.downloadFile(attachment.url);
      final controller = PdfController(
        document: PdfDocument.openData(bytes),
      );
      if (mounted) {
        setState(() {
          _controller = controller;
          _isLoading = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Không tải được file PDF.\n${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  void _prevPage() {
    if (_currentPage > 1) {
      _controller!.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      _flashOverlay();
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      _controller!.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    } else {
      _controller!.jumpToPage(1);
    }
    _flashOverlay();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller?.dispose();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final attachment =
        ModalRoute.of(context)!.settings.arguments as Attachment;

    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildBody(attachment),
    );
  }

  Widget _buildBody(Attachment attachment) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Đang tải PDF...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Quay lại'),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        // PDF viewer
        PdfView(
          controller: _controller!,
          onDocumentLoaded: (doc) {
            setState(() => _totalPages = doc.pagesCount);
          },
          onPageChanged: (page) {
            setState(() => _currentPage = page);
          },
        ),

        // Vùng chạm nửa trái / nửa phải — toàn màn hình
        if (_totalPages > 0)
          Positioned.fill(
            child: Row(
              children: [
                // Nửa trái — trang trước
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _prevPage,
                    onDoubleTap: _toggleOverlay,
                  ),
                ),
                // Nửa phải — trang kế / về đầu
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _nextPage,
                    onDoubleTap: _toggleOverlay,
                  ),
                ),
              ],
            ),
          ),

        // Floating overlay — tự ẩn sau 3 giây, double-tap để bật/tắt
        AnimatedOpacity(
          opacity: _showOverlay ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(
            ignoring: !_showOverlay,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black54, Colors.transparent],
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      icon:
                          const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        attachment.displayLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_totalPages > 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Text(
                          '$_currentPage / $_totalPages',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
