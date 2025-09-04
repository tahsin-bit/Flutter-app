import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LocationFilterWidget extends StatelessWidget {
  final String selectedLocation;
  final List<String> locations;
  final Function(String) onLocationChanged;

  const LocationFilterWidget({
    super.key,
    required this.selectedLocation,
    required this.locations,
    required this.onLocationChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'location_on',
            color: isDark
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
            size: 5.w,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedLocation,
                isDense: true,
                icon: CustomIconWidget(
                  iconName: 'expand_more',
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                  size: 5.w,
                ),
                style: Theme.of(context).textTheme.bodyMedium,
                dropdownColor:
                    isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                items: locations.map((String location) {
                  return DropdownMenuItem<String>(
                    value: location,
                    child: Row(
                      children: [
                        if (location != 'All Locations') ...[
                          CustomIconWidget(
                            iconName: 'place',
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                            size: 4.w,
                          ),
                          SizedBox(width: 2.w),
                        ] else ...[
                          CustomIconWidget(
                            iconName: 'public',
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                            size: 4.w,
                          ),
                          SizedBox(width: 2.w),
                        ],
                        Expanded(
                          child: Text(
                            location,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: location == selectedLocation
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: location == selectedLocation
                                      ? (isDark
                                          ? AppTheme.primaryDark
                                          : AppTheme.primaryLight)
                                      : null,
                                ),
                          ),
                        ),
                        if (location == selectedLocation)
                          CustomIconWidget(
                            iconName: 'check',
                            color: isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight,
                            size: 4.w,
                          ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    onLocationChanged(newValue);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
