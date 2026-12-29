import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.notifications;

    return EmeraldHeaderScaffold(
      title: 'Notifications',
      subtitle: 'AI eligibility alerts & account updates',
      actions: [
        if (items.isNotEmpty)
          TextButton(
            onPressed: () =>
                context.read<AppState>().markAllNotificationsRead(),
            child: const Text(
              'Mark all read',
              style: TextStyle(color: AppColors.limeAccent),
            ),
          ),
      ],
      body: items.isEmpty
          ? const EmptyStateCard(
              icon: Icons.notifications_none_rounded,
              title: 'No Notifications Yet',
              message:
                  'Alerts for your AI eligibility predictions and uploaded documents will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final item = items[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: item.isRead
                      ? null
                      : () => context.read<AppState>().markNotificationRead(
                          item.id,
                        ),
                  child: SectionCard(
                    backgroundColor: item.isRead
                        ? AppColors.surfaceLowest
                        : AppColors.secondary.withValues(alpha: 0.35),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge.success(item.category),
                            Text(
                              AppFormatters.shortDate(item.timestamp),
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.message,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
