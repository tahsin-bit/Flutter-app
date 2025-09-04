import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/app_export.dart';
import 'package:roktalap/widgets/custom_image_widget.dart'; // CustomImageWidget ইম্পোর্ট করা হয়েছে
import 'package:roktalap/widgets/custom_icon_widget.dart'; // CustomIconWidget ইম্পোর্ট করা হয়েছে

class DonorProfileModalWidget extends StatefulWidget {
  final Map<String, dynamic> donor;
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final Function(double rating, String comment) onReviewSubmitted; // Add this line

  const DonorProfileModalWidget({
    Key? key,
    required this.donor,
    required this.onCall,
    required this.onMessage,
    required this.onReviewSubmitted, required void Function() onCopyPhone, // Add this line
  }) : super(key: key);

  @override
  State<DonorProfileModalWidget> createState() => _DonorProfileModalWidgetState();
}

class _DonorProfileModalWidgetState extends State<DonorProfileModalWidget> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isActive = widget.donor['isActive'] ?? false;
    final bool isVerified = widget.donor['isVerified'] ?? false;
    final DateTime lastActive = widget.donor['lastActive'] ?? DateTime.now();
    final DateTime lastDonation = widget.donor['lastDonation'] ?? DateTime.now();
    final List<dynamic> reviews = widget.donor['reviews'] ?? [];

    return Container(
        height: 80.h,
        decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(children: [
          // Handle
          Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2))),

          Expanded(
              child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Header
                        Center(
                            child: Column(children: [
                              // Profile Picture with Status
                              Stack(children: [
                                Container(
                                    width: 25.w,
                                    height: 25.w,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: isActive
                                                ? AppTheme.successLight
                                                : isDark
                                                ? AppTheme.dividerDark
                                                : AppTheme.dividerLight,
                                            width: 3)),
                                    child: ClipOval(
                                        child: CustomImageWidget(
                                            imageUrl: widget.donor['avatar'] ?? '', // Changed to 'avatar' as per mock data
                                            width: 25.w,
                                            height: 25.w,
                                            fit: BoxFit.cover))),

                                // Blood Type Badge
                                Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 2.w, vertical: 0.5.h),
                                        decoration: BoxDecoration(
                                            color: isDark
                                                ? AppTheme.primaryDark
                                                : AppTheme.primaryLight,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                                color: isDark
                                                    ? AppTheme.surfaceDark
                                                    : AppTheme.surfaceLight,
                                                width: 2)),
                                        child: Text(widget.donor['bloodType'] ?? 'Unknown',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600)))),
                              ]),

                              SizedBox(height: 2.h),

                              // Name and Verification
                              Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(widget.donor['name'] ?? 'Unknown',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(
                                            fontWeight: FontWeight.w600)),
                                    if (isVerified) ...[
                                      SizedBox(width: 2.w),
                                      Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 2.w, vertical: 0.5.h),
                                          decoration: BoxDecoration(
                                              color: AppTheme.successLight
                                                  .withOpacity(0.1), // Corrected to use withOpacity
                                              borderRadius:
                                              BorderRadius.circular(12)),
                                          child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                CustomIconWidget(
                                                    iconName: 'verified',
                                                    color: AppTheme.successLight,
                                                    size: 3.w),
                                                SizedBox(width: 1.w),
                                                Text('Verified Donor',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                        color: AppTheme
                                                            .successLight,
                                                        fontWeight:
                                                        FontWeight.w500)),
                                              ])),
                                    ],
                                  ]),

                              SizedBox(height: 1.h),

                              // Location and Distance
                              Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomIconWidget(
                                        iconName: 'location_on',
                                        color: isDark
                                            ? AppTheme.textSecondaryDark
                                            : AppTheme.textSecondaryLight,
                                        size: 4.w),
                                    SizedBox(width: 1.w),
                                    Text(
                                        '${widget.donor['distance']?.toStringAsFixed(1)}km away • ${widget.donor['location']}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                            color: isDark
                                                ? AppTheme.textSecondaryDark
                                                : AppTheme.textSecondaryLight)),
                                  ]),

                              SizedBox(height: 1.h),

                              // Status
                              Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 3.w, vertical: 1.h),
                                  decoration: BoxDecoration(
                                      color: isActive
                                          ? AppTheme.successLight
                                          .withOpacity(0.1) // Corrected to use withOpacity
                                          : isDark
                                          ? AppTheme.textSecondaryDark
                                          .withOpacity(0.1)
                                          : AppTheme.textSecondaryLight
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                            width: 2.w,
                                            height: 2.w,
                                            decoration: BoxDecoration(
                                                color: isActive
                                                    ? AppTheme.successLight
                                                    : isDark
                                                    ? AppTheme.textSecondaryDark
                                                    : AppTheme
                                                    .textSecondaryLight,
                                                shape: BoxShape.circle)),
                                        SizedBox(width: 2.w),
                                        Text(
                                            isActive
                                                ? 'Active now'
                                                : 'Last seen ${timeago.format(lastActive)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                color: isActive
                                                    ? AppTheme.successLight
                                                    : isDark
                                                    ? AppTheme
                                                    .textSecondaryDark
                                                    : AppTheme
                                                    .textSecondaryLight,
                                                fontWeight: FontWeight.w500)),
                                      ])),
                            ])),

                        SizedBox(height: 4.h),

                        // Donation Statistics
                        Row(children: [
                          Expanded(
                              child: Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.surfaceDark
                                          : AppTheme.surfaceLight,
                                      borderRadius: BorderRadius.circular(12)),
                                  child: Column(children: [
                                    Text('${widget.donor['totalDonations'] ?? 0}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                            color: isDark
                                                ? AppTheme.primaryDark
                                                : AppTheme.primaryLight,
                                            fontWeight: FontWeight.w700)),
                                    SizedBox(height: 0.5.h),
                                    Text('Total Donations',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                            color: isDark
                                                ? AppTheme.textSecondaryDark
                                                : AppTheme
                                                .textSecondaryLight),
                                        textAlign: TextAlign.center),
                                  ]))),
                          SizedBox(width: 3.w),
                          Expanded(
                              child: Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.surfaceDark
                                          : AppTheme.surfaceLight,
                                      borderRadius: BorderRadius.circular(12)),
                                  child: Column(children: [
                                    Text(
                                        timeago.format(lastDonation,
                                            allowFromNow: true),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                            color: isDark
                                                ? AppTheme.primaryDark
                                                : AppTheme.primaryLight,
                                            fontWeight: FontWeight.w600),
                                        textAlign: TextAlign.center),
                                    SizedBox(height: 0.5.h),
                                    Text('Last Donation',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                            color: isDark
                                                ? AppTheme.textSecondaryDark
                                                : AppTheme
                                                .textSecondaryLight),
                                        textAlign: TextAlign.center),
                                  ]))),
                        ]),

                        SizedBox(height: 3.h),

                        // Rating Section
                        Text('Reviews',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w600)),

                        SizedBox(height: 1.h),

                        Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.surfaceDark
                                    : AppTheme.surfaceLight,
                                borderRadius: BorderRadius.circular(12)),
                            child: Column(children: [
                              // Overall Rating
                              Row(children: [
                                Row(
                                    children: List.generate(5, (index) {
                                      final rating = widget.donor['rating'] ?? 0.0;
                                      return CustomIconWidget(
                                          iconName: index < rating.floor()
                                              ? 'star'
                                              : 'star_border',
                                          color: const Color(0xFFFFB300),
                                          size: 5.w);
                                    })),
                                SizedBox(width: 2.w),
                                Text('${widget.donor['rating']?.toStringAsFixed(1)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                        fontWeight: FontWeight.w600)),
                                SizedBox(width: 2.w),
                                Text('(${reviews.length} reviews)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                        color: isDark
                                            ? AppTheme.textSecondaryDark
                                            : AppTheme.textSecondaryLight)),
                              ]),

                              if (reviews.isNotEmpty) ...[
                                SizedBox(height: 2.h),
                                const Divider(),
                                SizedBox(height: 2.h),

                                // Individual Reviews
                                ...reviews
                                    .take(2)
                                    .map((review) => Container(
                                    margin: EdgeInsets.only(bottom: 2.h),
                                    child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                              children:
                                              List.generate(5, (index) {
                                                final rating =
                                                    review['rating'] ?? 0;
                                                return CustomIconWidget(
                                                    iconName: index < rating
                                                        ? 'star'
                                                        : 'star_border',
                                                    color:
                                                    const Color(0xFFFFB300),
                                                    size: 3.w);
                                              })),
                                          SizedBox(height: 1.h),
                                          Text(review['comment'] ?? '',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium),
                                        ])))
                                    .toList(),
                              ],
                              SizedBox(height: 2.h), // Added space before button
                              ElevatedButton(
                                onPressed: () {
                                  _showReviewSubmissionDialog(context, widget.onReviewSubmitted); // Call a helper function to show dialog
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text('Leave a Review'),
                              ),
                            ])),

                        SizedBox(height: 3.h),

                        // About Section
                        if (widget.donor['about'] != null) ...[
                          Text('About',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                          SizedBox(height: 1.h),
                          Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                  color: isDark
                                      ? AppTheme.surfaceDark
                                      : AppTheme.surfaceLight,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(widget.donor['about'] ?? '',
                                  style:
                                  Theme.of(context).textTheme.bodyMedium)),
                          SizedBox(height: 3.h),
                        ],
                      ]))),

          // Action Buttons
          Container(
              padding: EdgeInsets.all(4.w),
              child: Row(children: [
                Expanded(
                    child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onCall();
                        },
                        icon: CustomIconWidget(
                            iconName: 'call',
                            color: isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight,
                            size: 5.w),
                        label: Text('Call Donor'),
                        style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 2.h)))),
                SizedBox(width: 3.w),
                Expanded(
                    child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onMessage();
                        },
                        icon: CustomIconWidget(
                            iconName: 'message',
                            color: Colors.white,
                            size: 5.w),
                        label: Text('Send Message'),
                        style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 2.h)))),
              ])),
        ]));
  }

  // Add this function within the _DonorProfileModalWidgetState class
  void _showReviewSubmissionDialog(BuildContext context, Function(double, String) onReviewSubmitted) {
    double _selectedRating = 5.0; // Default rating
    TextEditingController _commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Leave a Review'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('How would you rate this donor?'),
                  SizedBox(height: 2.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < _selectedRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 8.w,
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedRating = (index + 1).toDouble();
                          });
                        },
                      );
                    }),
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: _commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Add a comment (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    onReviewSubmitted(_selectedRating, _commentController.text);
                    Navigator.pop(context);
                  },
                  child: Text('Submit Review'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
