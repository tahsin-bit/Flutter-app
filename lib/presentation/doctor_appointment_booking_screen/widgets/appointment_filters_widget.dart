import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AppointmentFiltersWidget extends StatelessWidget {
  final TextEditingController searchController;
  final String selectedSpecialty;
  final String selectedLocation;
  final String selectedHospital;
  final List<String> specialties;
  final List<String> locations;
  final List<String> hospitals;
  final Function(String) onSearchChanged;
  final Function(String) onSpecialtyChanged;
  final Function(String) onLocationChanged;
  final Function(String) onHospitalChanged;

  const AppointmentFiltersWidget({
    Key? key,
    required this.searchController,
    required this.selectedSpecialty,
    required this.selectedLocation,
    required this.selectedHospital,
    required this.specialties,
    required this.locations,
    required this.hospitals,
    required this.onSearchChanged,
    required this.onSpecialtyChanged,
    required this.onLocationChanged,
    required this.onHospitalChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search doctors, specialties, hospitals...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                    size: 5.w,
                  ),
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                        icon: CustomIconWidget(
                          iconName: 'clear',
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 5.w,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Filter Row 1 - Specialty and Location
          Row(
            children: [
              // Specialty Filter
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedSpecialty,
                      isDense: true,
                      icon: CustomIconWidget(
                        iconName: 'expand_more',
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        size: 4.w,
                      ),
                      items: specialties.map((String specialty) {
                        return DropdownMenuItem<String>(
                          value: specialty,
                          child: Row(
                            children: [
                              CustomIconWidget(
                                iconName: specialty == 'All Specialties'
                                    ? 'medical_services'
                                    : _getSpecialtyIcon(specialty),
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                                size: 3.w,
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  specialty,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          onSpecialtyChanged(newValue);
                        }
                      },
                    ),
                  ),
                ),
              ),

              SizedBox(width: 3.w),

              // Location Filter
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedLocation,
                      isDense: true,
                      icon: CustomIconWidget(
                        iconName: 'expand_more',
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        size: 4.w,
                      ),
                      items: locations.map((String location) {
                        return DropdownMenuItem<String>(
                          value: location,
                          child: Row(
                            children: [
                              CustomIconWidget(
                                iconName: 'location_on',
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                                size: 3.w,
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  location,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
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
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Filter Row 2 - Hospital
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedHospital,
                isDense: true,
                isExpanded: true,
                icon: CustomIconWidget(
                  iconName: 'expand_more',
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                  size: 4.w,
                ),
                items: hospitals.map((String hospital) {
                  return DropdownMenuItem<String>(
                    value: hospital,
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'local_hospital',
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 3.w,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            hospital,
                            style: Theme.of(context).textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    onHospitalChanged(newValue);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSpecialtyIcon(String specialty) {
    switch (specialty.toLowerCase()) {
      case 'cardiologist':
        return 'favorite';
      case 'pediatrician':
        return 'child_care';
      case 'gynecologist':
        return 'pregnant_woman';
      case 'orthopedic':
        return 'accessibility';
      case 'dermatologist':
        return 'face';
      case 'general medicine':
        return 'healing';
      case 'emergency care':
        return 'emergency';
      default:
        return 'medical_services';
    }
  }
}
