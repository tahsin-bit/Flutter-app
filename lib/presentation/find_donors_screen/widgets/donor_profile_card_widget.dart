import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago;
// import 'package:flutter/services.dart'; // Not needed if no copy functionality in card

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../widgets/custom_image_widget.dart';

class DonorProfileCardWidget extends StatelessWidget {
  final Map<String, dynamic> donor;
  final VoidCallback onTap;
  final VoidCallback onCopyPhone; // Re-added
  final VoidCallback onMessage; // Re-added

  const DonorProfileCardWidget({
    Key? key,
    required this.donor,
    required this.onTap,
    required this.onCopyPhone, // Re-added to constructor
    required this.onMessage, required Null Function() onCall, // Re-added to constructor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column( // Changed to Column to stack profile info and buttons
          children: [
            Row( // Row for profile picture and details
              crossAxisAlignment: CrossAxisAlignment.center, // Vertically center align content
              children: [
                // Profile Picture with Blood Type Badge (Updated)
                Stack(
                  children: [
                    Container(
                      width: 18.w,
                      height: 18.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lightTheme.primaryColor.withOpacity(0.1), // Light red background as in image
                      ),
                      child: ClipOval(
                        child: CustomImageWidget(
                          imageUrl: donor['avatar'] ?? '',
                          width: 18.w,
                          height: 18.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    // Blood Type Badge (Updated position and style)
                    Positioned(
                      bottom: 0,
                      right: 0, // Adjusted to be on the right side
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.3.h),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.primaryColor, // Red background as in image
                          borderRadius: BorderRadius.circular(4), // Slightly rounded corners
                        ),
                        child: Text(
                          donor['bloodType'] ?? 'Unknown',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 8.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name (Updated style)
                      Text(
                        donor['name'] ?? 'Unknown',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      // Donation Count (Updated style)
                      Text(
                        'Donation: ${donor['totalDonations'] ?? 0}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                        ),
                      ),
                      // Last Donation Date (Updated style)
                      Text(
                        'Last donation: ${timeago.format(donor['lastDonation'] ?? DateTime.now(), locale: 'en_short')}', // Using timeago for concise format
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      // Location (Updated style with icon)
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'location_on',
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                            size: 3.5.w,
                          ),
                          SizedBox(width: 1.w),
                          Expanded(
                            child: Text(
                              donor['location'] ?? 'Unknown Location',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h), // Space between profile info and buttons

            // Call and Message Buttons (Added as per request)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onCopyPhone, // Uses the onCopyPhone callback
                    icon: CustomIconWidget(
                      iconName: 'call',
                      color: AppTheme.primaryLight,
                      size: 5.w,
                    ),
                    label: Text(
                      'Call',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor, // White background
                      foregroundColor: AppTheme.primaryLight, // Red text
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: AppTheme.primaryLight), // Red border
                      ),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      elevation: 0, // No shadow for outlined look
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onMessage, // Uses the onMessage callback
                    icon: CustomIconWidget(
                      iconName: 'message',
                      color: Colors.white,
                      size: 5.w,
                    ),
                    label: Text(
                      'Message',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryLight, // Red background
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      elevation: 0, // No shadow for flat look
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Container( // Placeholder for the third icon, if needed
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.textSecondaryLight.withOpacity(0.5)),
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: 'person', // Placeholder icon
                      color: AppTheme.textSecondaryLight,
                      size: 5.w,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
