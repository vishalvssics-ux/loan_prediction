import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class UploadedDocumentsScreen extends StatelessWidget {
  const UploadedDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final docs = context.watch<AppState>().documents;

    return EmeraldHeaderScaffold(
      title: 'Uploaded Documents',
      subtitle: 'KYC, income & financial verification files',
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.limeAccent,
        foregroundColor: AppColors.onLimeAccent,
        onPressed: () => Navigator.pushNamed(context, AppRoutes.documentUpload),
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text(
          'Upload',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: docs.isEmpty
          ? EmptyStateCard(
              icon: Icons.folder_open_rounded,
              title: 'No Documents Uploaded',
              message:
                  'Upload your KYC and income proofs to strengthen your personal loan application.',
              actionLabel: 'Upload Document',
              onAction: () =>
                  Navigator.pushNamed(context, AppRoutes.documentUpload),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 84),
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final doc = docs[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.documentPreview,
                    arguments: doc,
                  ),
                  child: SectionCard(
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${doc.category} • ${doc.fileSize} • ${AppFormatters.shortDate(doc.uploadedAt)}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        doc.status == 'Verified'
                            ? StatusBadge.success(doc.status)
                            : StatusBadge.warning(doc.status),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
