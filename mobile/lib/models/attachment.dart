class Attachment {
  final int id;
  final String type; // PDF_SCORE | PDF_PART | AUDIO_MP3
  final String? label;
  final String url; // e.g. /api/files/songs/1/file.pdf
  final int? fileSize;

  const Attachment({
    required this.id,
    required this.type,
    this.label,
    required this.url,
    this.fileSize,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) => Attachment(
        id: json['id'] as int,
        type: json['type'] as String,
        label: json['label'] as String?,
        url: json['url'] as String,
        fileSize: json['fileSize'] as int?,
      );

  bool get isPdf => type == 'PDF_SCORE' || type == 'PDF_PART';
  bool get isAudio => type == 'AUDIO_MP3';

  String get displayLabel => label ?? _defaultLabel;

  String get _defaultLabel => switch (type) {
        'PDF_SCORE' => 'Tổng phổ',
        'PDF_PART' => 'PDF nhạc cụ',
        'AUDIO_MP3' => 'Audio MP3',
        _ => type,
      };

  String get fileSizeLabel {
    if (fileSize == null) return '';
    if (fileSize! > 1024 * 1024) {
      return '${(fileSize! / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    return '${(fileSize! / 1024).toStringAsFixed(0)} KB';
  }
}
