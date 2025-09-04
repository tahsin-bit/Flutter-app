import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import './emergency_request_card_widget.dart';

class EmergencyRequestsSectionWidget extends StatelessWidget {
  final List<Map<String, dynamic>> emergencyRequests;
  final VoidCallback? onRefresh;

  const EmergencyRequestsSectionWidget({
    super.key,
    required this.emergencyRequests,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Emergency Requests',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              IconButton(
                onPressed: onRefresh,
                icon: CustomIconWidget(
                  iconName: 'refresh',
                  color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  size: 5.w,
                ),
                tooltip: 'Refresh requests',
              ),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        emergencyRequests.isEmpty
            ? _buildEmptyState(context, isDark)
            : SizedBox(
                height: 32.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: emergencyRequests.length,
                  itemBuilder: (context, index) {
                    final request = emergencyRequests[index];
                    return EmergencyRequestCardWidget(
                      request: request,
                      onCall: () => _handleCallRequest(context, request),
                      onViewLocation: () =>
                          _handleViewLocation(context, request),
                      onMarkHelped: () => _handleMarkHelped(context, request),
                    );
                  },
                ),
              ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppTheme.dividerDark.withValues(alpha: 0.3)
              : AppTheme.dividerLight.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'volunteer_activism',
            color: isDark
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
            size: 12.w,
          ),
          SizedBox(height: 2.h),
          Text(
            'No Emergency Requests',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Great news! There are no urgent blood requests in your area right now.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2.h),
          TextButton.icon(
            onPressed: onRefresh,
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              size: 4.w,
            ),
            label: const Text('Check Again'),
            style: TextButton.styleFrom(
              foregroundColor:
                  isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
            ),
          ),
        ],
      ),
    );
  }

  void _handleCallRequest(BuildContext context, Map<String, dynamic> request) {
    // Phone number is already copied in the card widget
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling ${request['recipientName'] ?? 'recipient'}...'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleViewLocation(BuildContext context, Map<String, dynamic> request) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Opening map for ${request['recipientName'] ?? 'recipient'}...'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleMarkHelped(BuildContext context, Map<String, dynamic> request) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Help'),
          content: Text(
              'Have you helped ${request['recipientName'] ?? 'this recipient'}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Thank you for helping! Request marked as resolved.'),
                    duration: Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}
