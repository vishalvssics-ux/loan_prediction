import '../entities/loan_document.dart';

abstract class DocumentRepository {
  List<LoanDocument> getDocuments();
  void addDocument(LoanDocument document);
  void removeDocument(String id);
}
