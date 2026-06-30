import 'package:flutter/material.dart';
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller == null) {
      final attachment =
          ModalRoute.of(context)!.settings.arguments as Attachment;
      _loadPdf(attachment);
    }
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

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final attachment =
        ModalRoute.of(context)!.settings.arguments as Attachment;

    return Scaffold(
      appBar: AppBar(
        title: Text(attachment.displayLabel),
        actions: [
          if (_totalPages > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '$_currentPage / $_totalPages',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Đang tải PDF...'),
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
              Text(_error!, textAlign: TextAlign.center),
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
        PdfView(
          controller: _controller!,
          onDocumentLoaded: (doc) {
            setState(() => _totalPages = doc.pagesCount);
          },
          onPageChanged: (page) {
            setState(() => _currentPage = page);
          },
        ),
        if (_totalPages > 0) ...[
          // Góc dưới trái — trang trước
          Positioned(
            left: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: _currentPage > 1
                  ? () => _controller!.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                      )
                  : null,
              child: const SizedBox(width: 100, height: 120),
            ),
          ),
          // Góc dưới phải — trang kế tiếp; trang cuối → về trang đầu
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () {
                if (_currentPage < _totalPages) {
                  _controller!.nextPage(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                  );
                } else {
                  _controller!.jumpToPage(1);
                }
              },
              child: const SizedBox(width: 100, height: 120),
            ),
          ),
        ],
      ],
    );
  }
}
