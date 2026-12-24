import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/date_utils.dart';
import 'package:memorae/core/widgets/empty_state_widget.dart';
import 'package:memorae/core/widgets/loading_widget.dart';
import 'package:memorae/features/documents/presentation/providers/documents_provider.dart';
import 'package:memorae/features/documents/presentation/widgets/document_card.dart';

/// Screen displaying expired, expiring soon, and upcoming document expirations.
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docsAsync = ref.watch(allDocumentsProvider);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(title: const Text('Reminders')),
      body: SafeArea(
        child: docsAsync.when(
          loading: () => const LoadingWidget(),
          error: (_, _) => const EmptyStateWidget(
            icon: Icons.error_outline,
            title: 'Unable to load reminders',
            description: 'Please try again.',
          ),
          data: (docs) {
            final withExpiry =
                docs.where((d) => d.expiryDate != null).toList();
            if (withExpiry.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.notifications_none_outlined,
                title: 'No expiry reminders',
                description:
                    'Add an expiry date to any document to track it here.',
              );
            }

            final expired = <Document>[];
            final expiringSoon = <Document>[];
            final upcoming = <Document>[];

            for (final doc in withExpiry) {
              switch (AppDateUtils.getExpiryStatus(doc.expiryDate)) {
                case ExpiryStatus.expired:
                  expired.add(doc);
                case ExpiryStatus.expiringSoon:
                  expiringSoon.add(doc);
                case ExpiryStatus.valid:
                  upcoming.add(doc);
                case ExpiryStatus.none:
                  break;
              }
            }

            return ListView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              children: [
                if (expired.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Expired (${expired.length})',
                    color: AppColors.error,
                  ),
                  ...expired.map(
                    (doc) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                      child: DocumentCard(
                        document: doc,
                        onTap: () => context.push(
                          RouteNames.documentDetailsPath(doc.id),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],
                if (expiringSoon.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Expiring Soon (${expiringSoon.length})',
                    color: AppColors.warning,
                  ),
                  ...expiringSoon.map(
                    (doc) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                      child: DocumentCard(
                        document: doc,
                        onTap: () => context.push(
                          RouteNames.documentDetailsPath(doc.id),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                ],
                if (upcoming.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Upcoming (${upcoming.length})',
                    color: AppColors.primaryGreen,
                  ),
                  ...upcoming.map(
                    (doc) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                      child: DocumentCard(
                        document: doc,
                        onTap: () => context.push(
                          RouteNames.documentDetailsPath(doc.id),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.color,
  });

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
      child: Text(
        title,
        style: AppTextStyles.subtitle.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
