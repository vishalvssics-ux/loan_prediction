import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/loan_document.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  final _titleController = TextEditingController();
  final _fileNameController = TextEditingController();
  String _category = 'Income Proof';

  @override
  void dispose() {
    _titleController.dispose();
    _fileNameController.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (_titleController.text.trim().isEmpty) return;
    await context.read<AppState>().addDocument(
      LoanDocument(
        id: 'DOC-${DateTime.now().millisecondsSinceEpoch % 10000}',
        title: _titleController.text.trim(),
        category: _category,
        fileName: _fileNameController.text.trim().isEmpty
            ? 'document.pdf'
            : _fileNameController.text.trim(),
        fileSize: '860 KB',
        uploadedAt: DateTime.now(),
        status: 'Pending Review',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document uploaded successfully')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return EmeraldHeaderScaffold(
      title: 'Document Upload',
      subtitle: 'Attach KYC or income proof document',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Document Category',
                prefixIcon: Icon(Icons.folder_outlined),
              ),
              items: const [
                'Identity Proof',
                'Address Proof',
                'Income Proof',
                'Financial Proof',
              ]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? 'Income Proof'),
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Document Title',
              controller: _titleController,
              icon: Icons.description_outlined,
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Selected File Name',
              controller: _fileNameController,
              icon: Icons.attach_file_rounded,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _upload,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: const Text('Upload Document'),
            ),
          ],
        ),
      ),
    );
  }
}
