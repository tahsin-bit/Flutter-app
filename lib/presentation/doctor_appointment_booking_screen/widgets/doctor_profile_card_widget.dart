import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DoctorProfileCardWidget extends StatelessWidget {
  final Map<String, dynamic> doctor;
  final VoidCallback onTap;
  final VoidCallback onBookNow;
  final bool showFullDetails;

  const DoctorProfileCardWidget({
    Key? key,
    required this.doctor,
    required this.onTap,
    required this.onBookNow,
    this.showFullDetails = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final DateTime nextSlot = doctor['nextSlot'] ?? DateTime.now();

    return GestureDetector(
        onTap: onTap,
        child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
                color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color:
                          isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                      blurRadius: 8,
                      offset: const Offset(0, 2)),
                ]),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Doctor Profile Header
              Row(children: [
                // Doctor Photo
                Container(
                    width: 18.w,
                    height: 18.w,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: isDark
                                ? AppTheme.dividerDark
                                : AppTheme.dividerLight,
                            width: 1)),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CustomImageWidget(
                            imageUrl: doctor['photo'] ?? '',
                            width: 18.w, height: 18.w, fit: BoxFit.cover))),

                SizedBox(width: 4.w),

                // Doctor Information
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      // Name
                      Text(doctor['name'] ?? 'Unknown Doctor',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),

                      SizedBox(height: 0.5.h),

                      // Specialization
                      Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.primaryDark.withValues(alpha: 0.2)
                                  : AppTheme.primaryLight
                                      .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(doctor['specialization'] ?? 'General',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                      color: isDark
                                          ? AppTheme.primaryDark
                                          : AppTheme.primaryLight,
                                      fontWeight: FontWeight.w600))),

                      SizedBox(height: 1.h),

                      // Hospital and Location
                      Row(children: [
                        CustomIconWidget(
                            iconName: 'local_hospital',
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                            size: 3.w),
                        SizedBox(width: 1.w),
                        Expanded(
                            child: Text(
                                doctor['hospital'] ?? 'Unknown Hospital',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: isDark
                                            ? AppTheme.textSecondaryDark
                                            : AppTheme.textSecondaryLight),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis)),
                      ]),

                      SizedBox(height: 0.5.h),

                      Row(children: [
                        CustomIconWidget(
                            iconName: 'location_on',
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                            size: 3.w),
                        SizedBox(width: 1.w),
                        Expanded(
                            child: Text(
                                '${doctor['distance']?.toStringAsFixed(1)}km • ${doctor['location']}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: isDark
                                            ? AppTheme.textSecondaryDark
                                            : AppTheme.textSecondaryLight),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis)),
                      ]),
                    ])),
              ]),

              SizedBox(height: 3.h),

              // Rating, Fee, and Availability Row
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                // Rating
                Row(children: [
                  CustomIconWidget(
                      iconName: 'star',
                      color: const Color(0xFFFFB300),
                      size: 4.w),
                  SizedBox(width: 1.w),
                  Text('${doctor['rating']?.toStringAsFixed(1)}',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(width: 1.w),
                  Text('(${doctor['reviewCount']})',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight)),
                ]),

                // Fee
                Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.successLight.withValues(alpha: 0.2)
                            : AppTheme.successLight.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text('৳${doctor['fee']}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.successLight,
                            fontWeight: FontWeight.w600))),
              ]),

              SizedBox(height: 2.h),

              // Availability Status
              Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                      color: _getAvailabilityColor(doctor['availability'] ?? '')
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: _getAvailabilityColor(
                                  doctor['availability'] ?? '')
                              .withValues(alpha: 0.3))),
                  child: Row(children: [
                    Container(
                        width: 2.w,
                        height: 2.w,
                        decoration: BoxDecoration(
                            color: _getAvailabilityColor(
                                doctor['availability'] ?? ''),
                            shape: BoxShape.circle)),
                    SizedBox(width: 2.w),
                    Text(doctor['availability'] ?? 'Unknown',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getAvailabilityColor(
                                doctor['availability'] ?? ''),
                            fontWeight: FontWeight.w500)),
                    const Spacer(),
                    Text(
                        'Next: ${DateFormat('MMM dd, hh:mm a').format(nextSlot)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight)),
                  ])),

              if (showFullDetails) ...[
                SizedBox(height: 3.h),

                // Additional Details
                Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.backgroundDark.withValues(alpha: 0.5)
                            : AppTheme.backgroundLight.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Degree and Experience
                          Row(children: [
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text('Degree',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                              color: isDark
                                                  ? AppTheme.textSecondaryDark
                                                  : AppTheme
                                                      .textSecondaryLight)),
                                  SizedBox(height: 0.5.h),
                                  Text(doctor['degree'] ?? 'MBBS',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w500)),
                                ])),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text('Experience',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                              color: isDark
                                                  ? AppTheme.textSecondaryDark
                                                  : AppTheme
                                                      .textSecondaryLight)),
                                  SizedBox(height: 0.5.h),
                                  Text(doctor['experience'] ?? '5+ years',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w500)),
                                ])),
                          ]),

                          SizedBox(height: 2.h),

                          // About
                          if (doctor['about'] != null) ...[
                            Text('About',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                        color: isDark
                                            ? AppTheme.textSecondaryDark
                                            : AppTheme.textSecondaryLight)),
                            SizedBox(height: 0.5.h),
                            Text(doctor['about'] ?? '',
                                style: Theme.of(context).textTheme.bodyMedium),
                            SizedBox(height: 2.h),
                          ],

                          // Languages
                          if (doctor['languages'] != null) ...[
                            Text('Languages',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                        color: isDark
                                            ? AppTheme.textSecondaryDark
                                            : AppTheme.textSecondaryLight)),
                            SizedBox(height: 0.5.h),
                            Wrap(
                                spacing: 2.w,
                                children: (doctor['languages'] as List<String>)
                                    .map((language) {
                                  return Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 2.w, vertical: 0.5.h),
                                      decoration: BoxDecoration(
                                          color: isDark
                                              ? AppTheme.dividerDark
                                                  .withValues(alpha: 0.5)
                                              : AppTheme.dividerLight
                                                  .withValues(alpha: 0.5),
                                          borderRadius:
                                              BorderRadius.circular(6)),
                                      child: Text(language,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall));
                                }).toList()),
                          ],
                        ])),
              ],

              SizedBox(height: 3.h),

              // Action Buttons
              Row(children: [
                if (!showFullDetails)
                  Expanded(
                      child: OutlinedButton(
                          onPressed: onTap,
                          child: Text('View Details'),
                          style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 1.5.h)))),
                if (!showFullDetails) SizedBox(width: 3.w),
                Expanded(
                    child: ElevatedButton.icon(
                        onPressed: onBookNow,
                        icon: CustomIconWidget(
                            iconName: 'calendar_today',
                            color: Colors.white,
                            size: 4.w),
                        label: Text('Book Now'),
                        style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 1.5.h)))),
              ]),
            ])));
  }

  Color _getAvailabilityColor(String availability) {
    switch (availability.toLowerCase()) {
      case 'available today':
        return AppTheme.successLight;
      case 'available tomorrow':
        return const Color(0xFFFF9800);
      case 'available this week':
        return const Color(0xFF2196F3);
      default:
        return AppTheme.textSecondaryLight;
    }
  }
}