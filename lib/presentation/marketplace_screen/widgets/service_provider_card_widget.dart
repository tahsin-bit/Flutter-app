import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ServiceProviderCardWidget extends StatelessWidget {
  final Map<String, dynamic> service;
  final VoidCallback onTap;
  final VoidCallback onBookNow;
  final bool isEmergency;

  const ServiceProviderCardWidget({
    super.key,
    required this.service,
    required this.onTap,
    required this.onBookNow,
    this.isEmergency = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: isEmergency
              ? Border.all(
                  color: const Color(0xFFD32F2F).withValues(alpha: 0.3),
                  width: 1,
                )
              : null,
        ),
        child: Column(
          children: [
            // Header Section
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Row(
                children: [
                  // Profile Image
                  Container(
                    width: 15.w,
                    height: 15.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color:
                          isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: service['image'] != null
                          ? CachedNetworkImage(
                              imageUrl: service['image'],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                child: CustomIconWidget(
                                  iconName: _getIconByType(service['type']),
                                  color: isDark
                                      ? AppTheme.textSecondaryDark
                                      : AppTheme.textSecondaryLight,
                                  size: 8.w,
                                ),
                              ),
                              errorWidget: (context, url, error) => Center(
                                child: CustomIconWidget(
                                  iconName: _getIconByType(service['type']),
                                  color: isDark
                                      ? AppTheme.textSecondaryDark
                                      : AppTheme.textSecondaryLight,
                                  size: 8.w,
                                ),
                              ),
                            )
                          : Center(
                              child: CustomIconWidget(
                                iconName: _getIconByType(service['type']),
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                                size: 8.w,
                              ),
                            ),
                    ),
                  ),

                  SizedBox(width: 3.w),

                  // Service Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                service['name'],
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isEmergency || service['isEmergency'] == true)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 2.w,
                                  vertical: 0.5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD32F2F),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '24/7',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        SizedBox(height: 0.5.h),

                        if (service['specialization'] != null)
                          Text(
                            service['specialization'],
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),

                        if (service['services'] != null)
                          Text(
                            service['services'],
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: isDark
                                      ? AppTheme.textSecondaryDark
                                      : AppTheme.textSecondaryLight,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                        if (service['hospital'] != null) ...[
                          SizedBox(height: 0.5.h),
                          Row(
                            children: [
                              CustomIconWidget(
                                iconName: 'location_city',
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                                size: 3.5.w,
                              ),
                              SizedBox(width: 1.w),
                              Expanded(
                                child: Text(
                                  service['hospital'],
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],

                        SizedBox(height: 0.5.h),

                        // Rating and Distance
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 4.w,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              '${service['rating']}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              '(${service['reviewCount']})',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
                                  ),
                            ),
                            SizedBox(width: 3.w),
                            CustomIconWidget(
                              iconName: 'location_on',
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                              size: 4.w,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              '${service['distance']} km',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Divider
            Divider(
              height: 1,
              color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
            ),

            // Footer Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                children: [
                  // Availability Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 2.w,
                              height: 2.w,
                              decoration: BoxDecoration(
                                color: _getAvailabilityColor(
                                    service['availability']),
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              service['availability'],
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: _getAvailabilityColor(
                                        service['availability']),
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: 0.5.h),
                        if (service['fee'] != null)
                          Text(
                            'Fee: ৳${service['fee']}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight,
                                ),
                          ),
                        if (service['startingPrice'] != null)
                          Text(
                            'From ৳${service['startingPrice']}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight,
                                ),
                          ),
                      ],
                    ),
                  ),

                  // Book Now Button
                  ElevatedButton(
                    onPressed: onBookNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isEmergency || service['isEmergency'] == true
                              ? const Color(0xFFD32F2F)
                              : (isDark
                                  ? AppTheme.primaryDark
                                  : AppTheme.primaryLight),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                          horizontal: 6.w, vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isEmergency || service['isEmergency'] == true
                          ? 'Call Now'
                          : 'Book Now',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getIconByType(String type) {
    switch (type) {
      case 'doctor':
        return 'medical_services';
      case 'hospital':
        return 'local_hospital';
      case 'ambulance':
        return 'airport_shuttle';
      default:
        return 'health_and_safety';
    }
  }

  Color _getAvailabilityColor(String availability) {
    if (availability.toLowerCase().contains('available')) {
      return const Color(0xFF4CAF50); // Green
    } else if (availability.toLowerCase().contains('busy')) {
      return const Color(0xFFFF9800); // Orange
    } else if (availability.toLowerCase().contains('emergency')) {
      return const Color(0xFFD32F2F); // Red
    } else {
      return const Color(0xFF757575); // Grey
    }
  }
}
