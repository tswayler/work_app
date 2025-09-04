class CV {
  final int id;
  final int userId;
  final String title;
  final String fileName;
  final String fileUrl;
  final DateTime dateUploaded;

  CV({
    required this.id,
    required this.userId,
    required this.title,
    required this.fileName,
    required this.fileUrl,
    required this.dateUploaded,
  });

  factory CV.fromMap(Map<String, dynamic> map) {
    final rawUrl = map['file_url'] ?? '';
    final fileUrl = rawUrl.replaceFirst('http://localhost:8000', 'http://10.0.2.2:8000');

    final fileName = map['file_name'] ??
        (fileUrl.trim().isNotEmpty ? Uri.parse(fileUrl).pathSegments.last : '');

    return CV(
      id: map['id'] ?? 0,
      userId: map['user_id'] ?? 0,
      title: map['title'] ?? '',
      fileName: fileName,
      fileUrl: fileUrl,
      dateUploaded: DateTime.tryParse(map['date_uploaded'] ?? map['created_at'] ?? '') ?? DateTime.now(),
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'file_name': fileName,
      'file_url': fileUrl,
      'date_uploaded': dateUploaded.toIso8601String(),
    };
  }
}
