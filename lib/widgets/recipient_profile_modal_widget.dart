import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago; // For timeago.format

import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import '../../widgets/custom_image_widget.dart'; // CustomImageWidget এর জন্য

class RecipientProfileModalWidget extends StatelessWidget {
  final Map<String, dynamic> recipient;
  final VoidCallback onCopyPhone;
  final VoidCallback onCall;
  final VoidCallback onMessage;

  const RecipientProfileModalWidget({
    Key? key,
    required this.recipient,
    required this.onCopyPhone,
    required this.onCall,
    required this.onMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentTheme = Theme.of(context);

    // Format last blood received date
    String lastBloodReceivedText = 'N/A';
    if (recipient['lastBloodReceived'] is DateTime) {
      lastBloodReceivedText = timeago.format(recipient['lastBloodReceived'] as DateTime);
    } else if (recipient['lastBloodReceived'] is String) {
      try {
        lastBloodReceivedText = timeago.format(DateTime.parse(recipient['lastBloodReceived']));
      } catch (e) {
        lastBloodReceivedText = recipient['lastBloodReceived'];
      }
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: currentTheme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8.w)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 10.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: currentTheme.colorScheme.onSurfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            SizedBox(height: 3.h),
            // Profile Picture and Blood Group Badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                CustomImageWidget(
                  networkImageUrl: recipient['profileImage'] ?? 'https://placehold.co/120x120/FF0000/FFFFFF?text=User',
                  width: 25.w,
                  height: 25.w,
                  fit: BoxFit.cover, imageUrl: '',

                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: currentTheme.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: currentTheme.scaffoldBackgroundColor, width: 0.8.w),
                    ),
                    child: Text(
                      recipient['bloodType'] ?? 'N/A',
                      style: currentTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            // Recipient Name and Verification
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  recipient['patientName'] ?? 'Unknown Recipient',
                  style: currentTheme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: currentTheme.colorScheme.onSurface,
                    fontSize: 18.sp,
                  ),
                ),
                SizedBox(width: 2.w),
                if (recipient['isVerified'] == true)
                  CustomIconWidget(
                    iconName: 'verified', // Assuming a verified icon
                    color: currentTheme.primaryColor,
                    size: 5.w,
                  ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              recipient['isVerified'] == true ? 'Verified Recipient' : 'Unverified Recipient',
              style: currentTheme.textTheme.bodyMedium?.copyWith(
                color: currentTheme.colorScheme.onSurfaceVariant,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(height: 3.h),
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: CustomIconWidget(iconName: 'call', color: Colors.white, size: 5.w),
                    label: Text(
                      'Call',
                      style: currentTheme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.sp,
                      ),
                    ),
                    onPressed: onCall,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentTheme.primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: CustomIconWidget(iconName: 'chat', color: Colors.white, size: 5.w),
                    label: Text(
                      'Message',
                      style: currentTheme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.sp,
                      ),
                    ),
                    onPressed: onMessage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentTheme.primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
            // Contact Info
            _buildSectionTitle(context, 'Contact Info'),
            _buildContactCard(currentTheme),
            SizedBox(height: 3.h),
            // Location
            _buildSectionTitle(context, 'Location'),
            _buildLocationCard(currentTheme),
            SizedBox(height: 3.h),
            // About Recipient
            if (recipient['about'] != null && recipient['about'].isNotEmpty) ...[
              _buildSectionTitle(context, 'About Recipient'),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w), // No horizontal padding here as card has its own
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(4.w),
                  decoration: AppTheme.cardDecoration(isLight: currentTheme.brightness == Brightness.light),
                  child: Text(
                    recipient['about'],
                    style: currentTheme.textTheme.bodyMedium?.copyWith(fontSize: 12.sp),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
            ],
            // Last Blood Received
            _buildSectionTitle(context, 'Last Blood Received'),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 0.w),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(4.w),
                decoration: AppTheme.cardDecoration(isLight: currentTheme.brightness == Brightness.light),
                child: Row(
                  children: [
                    CustomIconWidget(iconName: 'calendar_today', color: currentTheme.primaryColor, size: 5.w),
                    SizedBox(width: 3.w),
                    Text(
                      lastBloodReceivedText,
                      style: currentTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final currentTheme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: currentTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(ThemeData currentTheme) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: AppTheme.cardDecoration(isLight: currentTheme.brightness == Brightness.light),
      child: Column(
        children: [
          _buildContactDetailRow('Phone', recipient['phone'], 'phone', currentTheme),
          Divider(color: currentTheme.dividerColor.withOpacity(0.5)),
          _buildContactDetailRow('Email', recipient['email'], 'email', currentTheme),
        ],
      ),
    );
  }

  Widget _buildContactDetailRow(String label, String? value, String iconName, ThemeData currentTheme) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: currentTheme.primaryColor,
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: currentTheme.textTheme.bodySmall?.copyWith(
                    color: currentTheme.colorScheme.onSurfaceVariant,
                    fontSize: 10.sp,
                  ),
                ),
                Text(
                  value ?? 'N/A',
                  style: currentTheme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onCopyPhone,
            icon: CustomIconWidget(
              iconName: 'copy',
              color: currentTheme.colorScheme.onSurfaceVariant,
              size: 5.w,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(ThemeData currentTheme) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: AppTheme.cardDecoration(isLight: currentTheme.brightness == Brightness.light),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: Row(
                children: [
                  CustomIconWidget(iconName: 'location_on', color: currentTheme.primaryColor, size: 6.w),
                  SizedBox(width: 2.w),
                  Text(
                    'Location',
                    style: currentTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: _buildLocationSubCard('Upazila', recipient['upazila'], 'location_on_outlined', currentTheme)),
              SizedBox(width: 2.w),
              Expanded(child: _buildLocationSubCard('District', recipient['zila'], 'location_city', currentTheme)),
            ],
          ),
          SizedBox(height: 2.w),
          Row(
            children: [
              Expanded(child: _buildLocationSubCard('Division', recipient['division'], 'map_outlined', currentTheme)),
              SizedBox(width: 2.w),
              Expanded(child: _buildLocationSubCard('Country', recipient['country'], 'public', currentTheme)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSubCard(String title, String? value, String iconName, ThemeData currentTheme) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: currentTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: currentTheme.primaryColor,
            size: 5.w,
          ),
          SizedBox(height: 0.5.h),
          Text(
            title,
            style: currentTheme.textTheme.bodySmall?.copyWith(
              color: currentTheme.colorScheme.onSurfaceVariant,
              fontSize: 10.sp,
            ),
          ),
          Text(
            value ?? 'N/A',
            style: currentTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }
}
