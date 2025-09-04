class CvModel {
  final int? id;                // ✅ Nullable now
  final String? fileName;       // ✅ Nullable
  final String? filePath;       // ✅ Nullable
  final String? fileUrl;        // ✅ Nullable

  CvModel({
    this.id,
    this.fileName,
    this.filePath,
    this.fileUrl,
  });

  factory CvModel.fromJson(Map<String, dynamic> json) {
    return CvModel(
      id: json['id'] as int?, // nullable parse
      fileName: json['file_name'] as String?,
      filePath: json['file_path'] as String?,
      fileUrl: json['cv_url'] as String? ?? json['file_url'] as String?, // handle both keys
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file_name': fileName,
      'file_path': filePath,
      'file_url': fileUrl,
    };
  }
}
