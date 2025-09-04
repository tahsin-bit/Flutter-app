import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago; // timeago ইম্পোর্ট করা হয়েছে

import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import '../../widgets/custom_image_widget.dart'; // CustomImageWidget ইম্পোর্ট করা হয়েছে

/// একটি আলাদা উইজেট যা "Active Donors" তালিকা প্রদর্শন করে।
class ActiveDonorsSection extends StatelessWidget {
  final List<Map<String, dynamic>> activeDonors;
  final Function(Map<String, dynamic>) onDonorTap; // এই কলব্যাকটি এখন full profile দেখানোর জন্য ব্যবহৃত হবে

  const ActiveDonorsSection({
    Key? key,
    required this.activeDonors,
    required this.onDonorTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            'Active Donors',
            style: currentTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(height: 1.h),
        SizedBox(
          height: 15.h, // Active Donors এর জন্য নির্দিষ্ট উচ্চতা
          child: ListView.builder(
            scrollDirection: Axis.horizontal, // অনুভূমিক স্ক্রল
            itemCount: activeDonors.length,
            itemBuilder: (context, index) {
              return Container(
                // প্রতিটি কার্ডের জন্য মার্জিন এবং প্রস্থ নির্ধারণ
                margin: EdgeInsets.symmetric(horizontal: 2.w),
                width: 30.w, // প্রতিটি কার্ডের জন্য নির্দিষ্ট প্রস্থ
                child: _buildActiveDonorProfileCard(context, activeDonors[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  // Active Donor Profile Card (পূর্ববর্তী ডিজাইন)
  Widget _buildActiveDonorProfileCard(BuildContext context, Map<String, dynamic> donor) {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে

    return GestureDetector(
      onTap: () => onDonorTap(donor), // এই onTap কলব্যাকটি নিশ্চিত করবে যে প্রোফাইল ওপেন হয়
      child: Container(
        decoration: BoxDecoration(
          color: currentTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none, // overflow দৃশ্যমান করার জন্য
              children: [
                CircleAvatar(
                  radius: 6.w,
                  backgroundColor: currentTheme.primaryColor.withOpacity(0.1),
                  backgroundImage: donor['profileImage'] != null
                      ? AssetImage(donor['profileImage'])
                      : null,
                  child: donor['profileImage'] == null
                      ? Icon(Icons.person, size: 6.w, color: currentTheme.primaryColor)
                      : null,
                ),
                Positioned(
                  bottom: -0.5.h, // ছবির নিচে ডানদিকে
                  right: -0.5.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.2.h),
                    decoration: BoxDecoration(
                      color: currentTheme.primaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      donor['bloodType'] ?? 'Unknown',
                      style: currentTheme.textTheme.bodySmall?.copyWith(
                        color: currentTheme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 8.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              donor['name'],
              style: currentTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (donor['isChattedWith'] == true)
              Text(
                'Chatted',
                style: currentTheme.textTheme.bodySmall?.copyWith(
                  color: currentTheme.colorScheme.secondary,
                  fontSize: 8.sp,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
