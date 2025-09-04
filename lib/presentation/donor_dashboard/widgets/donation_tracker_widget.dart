import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DonationTrackerWidget extends StatelessWidget {
  final int totalDonations;
  final int nextMilestone;

  const DonationTrackerWidget({
    super.key,
    required this.totalDonations,
    required this.nextMilestone,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double progress = totalDonations / nextMilestone;
    final int donationsToNext = nextMilestone - totalDonations;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Donation Progress',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              _buildMilestoneBadge(context, isDark),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalDonations',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: isDark
                                    ? AppTheme.primaryDark
                                    : AppTheme.primaryLight,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    Text(
                      'Total Donations',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 4.w),
              CustomIconWidget(
                iconName: 'local_hospital',
                color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                size: 8.w,
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Next Milestone',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    '$donationsToNext more to go',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                        ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress > 1.0 ? 1.0 : progress,
                  backgroundColor: isDark
                      ? AppTheme.primaryDark.withValues(alpha: 0.2)
                      : AppTheme.primaryLight.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  ),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneBadge(BuildContext context, bool isDark) {
    String badgeText = '';
    Color badgeColor = isDark ? AppTheme.successDark : AppTheme.successLight;

    if (totalDonations >= 50) {
      badgeText = 'Hero';
      badgeColor = const Color(0xFFFFD700); // Gold
    } else if (totalDonations >= 25) {
      badgeText = 'Champion';
      badgeColor = const Color(0xFFC0C0C0); // Silver
    } else if (totalDonations >= 10) {
      badgeText = 'Supporter';
      badgeColor = const Color(0xFFCD7F32); // Bronze
    } else if (totalDonations >= 5) {
      badgeText = 'Helper';
    } else if (totalDonations >= 1) {
      badgeText = 'Starter';
    }

    return badgeText.isNotEmpty
        ? Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: badgeColor, width: 1),
            ),
            child: Text(
              badgeText,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 9.sp,
                  ),
            ),
          )
        : const SizedBox.shrink();
  }
}
