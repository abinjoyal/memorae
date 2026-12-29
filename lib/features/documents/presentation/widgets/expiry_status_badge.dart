import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/date_utils.dart';

/// Status pill indicating whether a document is valid, expiring soon, or expired.
class ExpiryStatusBadge extends StatelessWidget {
  const ExpiryStatusBadge({
    required this.expiryDate,
    super.key,
  });

  final DateTime? expiryDate;

  @override
  Widget build(BuildContext context) {
    final status = AppDateUtils.getExpiryStatus(expiryDate);
    final (label, color) = switch (status) {
      ExpiryStatus.valid => ('Valid', AppColors.success),
      ExpiryStatus.expiringSoon => ('Expiring Soon', AppColors.warning),
      ExpiryStatus.expired => ('Expired', AppColors.error),
      ExpiryStatus.none => ('No Expiry', AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm + 2,
        vertical: AppDimensions.spacingXs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
