import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/loan_document.dart';

class DocumentPreviewScreen extends StatelessWidget {
  const DocumentPreviewScreen({super.key, this.document});

  final LoanDocument? document;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final doc = document ??
        (state.documents.isNotEmpty ? state.documents.first : null);

    if (doc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Document Preview')),
        body: const EmptyStateCard(
          icon: Icons.description_outlined,
          title: 'No Document Selected',
          message: 'Upload a document first to preview its details.',
        ),
      );
    }

    return EmeraldHeaderScaffold(
      title: 'Document Preview',
      subtitle: 'Review uploaded document details',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.secondary),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.picture_as_pdf_rounded,
                    size: 64,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    doc.fileName,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                children: [
                  InfoRow(label: 'Document Title', value: doc.title),
                  const Divider(),
                  InfoRow(label: 'Category', value: doc.category),
                  const Divider(),
                  InfoRow(label: 'File Size', value: doc.fileSize),
                  const Divider(),
                  InfoRow(
                    label: 'Uploaded On',
                    value: AppFormatters.shortDate(doc.uploadedAt),
                  ),
                  const Divider(),
                  InfoRow(label: 'Verification Status', value: doc.status),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                await context.read<AppState>().removeDocument(doc.id);
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Remove Document'),
            ),
          ],
        ),
      ),
    );
  }
}
