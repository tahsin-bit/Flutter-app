import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmergencyRequestCardWidget extends StatelessWidget {
  final Map<String, dynamic> request;
  final VoidCallback? onCall;
  final VoidCallback? onViewLocation;
  final VoidCallback? onMarkHelped;

  const EmergencyRequestCardWidget({
    super.key,
    required this.request,
    this.onCall,
    this.onViewLocation,
    this.onMarkHelped,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String recipientName =
        (request['recipientName'] as String?) ?? 'Unknown';
    final String bloodType = (request['bloodType'] as String?) ?? 'Unknown';
    final String phoneNumber = (request['phoneNumber'] as String?) ?? '';
    final double distance = (request['distance'] as num?)?.toDouble() ?? 0.0;
    final DateTime requestTime =
        request['requestTime'] as DateTime? ?? DateTime.now();
    final int hoursRemaining = _calculateHoursRemaining(requestTime);

    return Container(
      width: 80.w,
      margin: EdgeInsets.only(right: 3.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppTheme.primaryDark.withValues(alpha: 0.3)
              : AppTheme.primaryLight.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'URGENT',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 8.sp,
                      ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: hoursRemaining <= 6
                      ? (isDark ? AppTheme.errorDark : AppTheme.errorLight)
                          .withValues(alpha: 0.2)
                      : (isDark ? AppTheme.successDark : AppTheme.successLight)
                          .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${hoursRemaining}h left',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: hoursRemaining <= 6
                            ? (isDark
                                ? AppTheme.errorDark
                                : AppTheme.errorLight)
                            : (isDark
                                ? AppTheme.successDark
                                : AppTheme.successLight),
                        fontWeight: FontWeight.w600,
                        fontSize: 9.sp,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              CircleAvatar(
                radius: 6.w,
                backgroundColor:
                    isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                child: Text(
                  bloodType,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.sp,
                      ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipientName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'location_on',
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 3.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          '${distance.toStringAsFixed(1)} km away',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
                                  ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _copyPhoneNumber(context, phoneNumber),
                  icon: CustomIconWidget(
                    iconName: 'phone',
                    color: Colors.white,
                    size: 4.w,
                  ),
                  label: Text(
                    'Call',
                    style: TextStyle(fontSize: 11.sp),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onViewLocation,
                  icon: CustomIconWidget(
                    iconName: 'map',
                    color:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    size: 4.w,
                  ),
                  label: Text(
                    'Map',
                    style: TextStyle(fontSize: 11.sp),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    side: BorderSide(
                      color:
                          isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    ),
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: onMarkHelped,
              icon: CustomIconWidget(
                iconName: 'check_circle_outline',
                color: isDark ? AppTheme.successDark : AppTheme.successLight,
                size: 4.w,
              ),
              label: Text(
                'Mark as Helped',
                style: TextStyle(fontSize: 11.sp),
              ),
              style: TextButton.styleFrom(
                foregroundColor:
                    isDark ? AppTheme.successDark : AppTheme.successLight,
                padding: EdgeInsets.symmetric(vertical: 1.h),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _calculateHoursRemaining(DateTime requestTime) {
    final now = DateTime.now();
    final expiryTime = requestTime.add(const Duration(hours: 24));
    final remaining = expiryTime.difference(now);
    return remaining.inHours > 0 ? remaining.inHours : 0;
  }

  void _copyPhoneNumber(BuildContext context, String phoneNumber) {
    if (phoneNumber.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: phoneNumber));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Phone number copied: $phoneNumber'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (onCall != null) onCall!();
    }
  }
}
