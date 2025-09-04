import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import './service_provider_card_widget.dart';

class FeaturedServicesWidget extends StatelessWidget {
  final List<Map<String, dynamic>> services;
  final Function(Map<String, dynamic>) onServiceTap;

  const FeaturedServicesWidget({
    super.key,
    required this.services,
    required this.onServiceTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (services.isEmpty) {
      return Container(
        height: 20.h,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(
                iconName: 'medical_services',
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
                size: 10.w,
              ),
              SizedBox(height: 2.h),
              Text(
                'No featured services available',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isDark
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 32.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 1.w),
        itemCount: services.length,
        itemBuilder: (context, index) {
          final service = services[index];

          return Container(
            width: 80.w,
            margin: EdgeInsets.only(
              right: index < services.length - 1 ? 3.w : 0,
            ),
            child: Stack(
              children: [
                ServiceProviderCardWidget(
                  service: service,
                  onTap: () => onServiceTap(service),
                  onBookNow: () => _handleBookNow(context, service),
                  isEmergency: service['isEmergency'] == true,
                ),

                // Featured Badge
                Positioned(
                  top: 3.w,
                  left: 3.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFFD700),
                          const Color(0xFFFFA000),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.white,
                          size: 3.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          'Featured',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleBookNow(BuildContext context, Map<String, dynamic> service) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;

        return AlertDialog(
          backgroundColor: isDark ? AppTheme.dialogDark : AppTheme.dialogLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.primaryDark.withValues(alpha: 0.1)
                      : AppTheme.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomIconWidget(
                  iconName: _getIconByType(service['type']),
                  color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  size: 6.w,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Book ${service['name']}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Details
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.surfaceDark.withValues(alpha: 0.5)
                      : AppTheme.surfaceLight.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (service['specialization'] != null) ...[
                      Text(
                        'Specialization: ${service['specialization']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      SizedBox(height: 1.h),
                    ],
                    if (service['services'] != null) ...[
                      Text(
                        'Services: ${service['services']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      SizedBox(height: 1.h),
                    ],
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          '${service['rating']} (${service['reviewCount']} reviews)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'location_on',
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          '${service['distance']} km away',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    if (service['fee'] != null) ...[
                      SizedBox(height: 1.h),
                      Text(
                        'Fee: ৳${service['fee']}',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight,
                                ),
                      ),
                    ],
                    if (service['startingPrice'] != null) ...[
                      SizedBox(height: 1.h),
                      Text(
                        'Starting from: ৳${service['startingPrice']}',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight,
                                ),
                      ),
                    ],
                  ],
                ),
              ),

              SizedBox(height: 2.h),

              // Quick Booking Form
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Preferred Date & Time',
                  hintText: 'Select your preferred slot',
                  prefixIcon: Icon(Icons.schedule),
                ),
              ),
              SizedBox(height: 2.h),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Contact Number',
                  hintText: 'Enter your phone number',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 2.h),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Special Requirements (Optional)',
                  hintText: 'Any specific needs or notes',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showBookingConfirmation(context, service);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: service['isEmergency'] == true
                    ? const Color(0xFFD32F2F)
                    : (isDark ? AppTheme.primaryDark : AppTheme.primaryLight),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                service['isEmergency'] == true ? 'Call Now' : 'Confirm Booking',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showBookingConfirmation(
      BuildContext context, Map<String, dynamic> service) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Booking Confirmed!',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                    ),
                  ),
                  Text(
                    'You will receive a confirmation call shortly.',
                    style: TextStyle(fontSize: 10.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF4CAF50),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.all(4.w),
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
}
