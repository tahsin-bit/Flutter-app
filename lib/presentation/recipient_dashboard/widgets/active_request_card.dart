import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ActiveRequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  final VoidCallback? onTap;

  const ActiveRequestCard({
    Key? key,
    required this.request,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeRemaining = _calculateTimeRemaining();
    final progressValue = _calculateProgress();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: AppTheme.cardDecoration(isLight: !isDark),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency Request',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.lightTheme.primaryColor,
                                ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            'Blood Type: ${request["bloodType"]}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 3.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: request["status"] == "active"
                            ? AppTheme.lightTheme.colorScheme.tertiary
                                .withValues(alpha: 0.1)
                            : AppTheme.lightTheme.colorScheme.error
                                .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        request["status"] == "active" ? "Active" : "Expired",
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: request["status"] == "active"
                                  ? AppTheme.lightTheme.colorScheme.tertiary
                                  : AppTheme.lightTheme.colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                // Progress bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Time Remaining',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          timeRemaining,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    LinearProgressIndicator(
                      value: progressValue,
                      backgroundColor:
                          isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progressValue > 0.5
                            ? AppTheme.lightTheme.colorScheme.tertiary
                            : progressValue > 0.25
                                ? Colors.orange
                                : AppTheme.lightTheme.colorScheme.error,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 2.h),

                // Response count and donor contacts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'people',
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          '${request["responseCount"]} responses',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if ((request["donorContacts"] as List).isNotEmpty)
                      TextButton(
                        onPressed: () => _showDonorContacts(context),
                        child: Text(
                          'View Contacts',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: AppTheme.lightTheme.primaryColor,
                                  ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _calculateTimeRemaining() {
    final createdAt = request["createdAt"] as DateTime;
    final expiresAt = createdAt.add(const Duration(hours: 24));
    final now = DateTime.now();

    if (now.isAfter(expiresAt)) {
      return "Expired";
    }

    final remaining = expiresAt.difference(now);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;

    return "${hours}h ${minutes}m";
  }

  double _calculateProgress() {
    final createdAt = request["createdAt"] as DateTime;
    final expiresAt = createdAt.add(const Duration(hours: 24));
    final now = DateTime.now();

    if (now.isAfter(expiresAt)) {
      return 0.0;
    }

    final totalDuration = expiresAt.difference(createdAt);
    final elapsed = now.difference(createdAt);

    return 1.0 - (elapsed.inMilliseconds / totalDuration.inMilliseconds);
  }

  void _showDonorContacts(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.symmetric(vertical: 1.h),
                width: 10.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                child: Text(
                  'Donor Contacts',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: (request["donorContacts"] as List).length,
                  itemBuilder: (context, index) {
                    final donor = (request["donorContacts"] as List)[index];
                    return _buildDonorContactCard(context, donor);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDonorContactCard(
      BuildContext context, Map<String, dynamic> donor) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 6.w,
                backgroundColor:
                    AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                child: CustomIconWidget(
                  iconName: 'person',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 24,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donor["name"],
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      'Blood Type: ${donor["bloodType"]}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _copyPhoneNumber(context, donor["phone"]),
                  icon: CustomIconWidget(
                    iconName: 'content_copy',
                    color: Colors.white,
                    size: 16,
                  ),
                  label: Text('Copy Phone'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _callDonor(donor["phone"]),
                  icon: CustomIconWidget(
                    iconName: 'call',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 16,
                  ),
                  label: Text('Call'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _copyPhoneNumber(BuildContext context, String phoneNumber) {
    Clipboard.setData(ClipboardData(text: phoneNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Phone number copied to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _callDonor(String phoneNumber) {
    // In a real app, this would use url_launcher to make a phone call
    // For now, we'll just show the phone number
    print('Calling: $phoneNumber');
  }
}
