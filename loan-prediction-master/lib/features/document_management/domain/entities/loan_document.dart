class LoanDocument {
  const LoanDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.fileName,
    required this.fileSize,
    required this.uploadedAt,
    required this.status,
  });

  final String id;
  final String title;
  final String category;
  final String fileName;
  final String fileSize;
  final DateTime uploadedAt;
  final String status; // Verified, Pending Review
}
