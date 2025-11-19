class RepoDocument {
  final int id;
  final String repoName;
  final String filePath;

  const RepoDocument({
    required this.id,
    required this.repoName,
    required this.filePath,
  });

  factory RepoDocument.fromJson(Map<String, dynamic> json) {
    return RepoDocument(
      id: json['id'] as int,
      repoName: json['repoName'] as String,
      filePath:
          json['file_path'] as String? ?? json['filePath'] as String? ?? '',
    );
  }

  static List<RepoDocument> fromJsonList(List<dynamic> data) {
    return data
        .whereType<Map<String, dynamic>>()
        .map(RepoDocument.fromJson)
        .toList();
  }
}
