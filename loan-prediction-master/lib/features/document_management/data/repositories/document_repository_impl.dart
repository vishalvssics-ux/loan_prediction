import '../../domain/entities/loan_document.dart';
import '../../domain/repositories/document_repository.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final List<LoanDocument> _documents = [
    LoanDocument(
      id: 'DOC-01',
      title: 'PAN Card',
      category: 'Identity Proof',
      fileName: 'pan_card_verified.pdf',
      fileSize: '420 KB',
      uploadedAt: DateTime.now().subtract(const Duration(days: 6)),
      status: 'Verified',
    ),
    LoanDocument(
      id: 'DOC-02',
      title: 'Salary Slip (Last 3 Months)',
      category: 'Income Proof',
      fileName: 'salary_slips_q4.pdf',
      fileSize: '1.1 MB',
      uploadedAt: DateTime.now().subtract(const Duration(days: 4)),
      status: 'Verified',
    ),
    LoanDocument(
      id: 'DOC-03',
      title: 'Bank Statement (6 Months)',
      category: 'Financial Proof',
      fileName: 'hdfc_statement_6m.pdf',
      fileSize: '2.4 MB',
      uploadedAt: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Pending Review',
    ),
  ];

  @override
  List<LoanDocument> getDocuments() => List.unmodifiable(_documents);

  @override
  void addDocument(LoanDocument document) => _documents.insert(0, document);

  @override
  void removeDocument(String id) => _documents.removeWhere((d) => d.id == id);
}
