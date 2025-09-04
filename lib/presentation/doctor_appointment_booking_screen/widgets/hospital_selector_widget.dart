import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class HospitalSelectorWidget extends StatelessWidget {
  final String selectedHospital;
  final List<String> hospitals;
  final Function(String) onHospitalChanged;

  const HospitalSelectorWidget({
    Key? key,
    required this.selectedHospital,
    required this.hospitals,
    required this.onHospitalChanged,
  }) : super(key: key);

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
                    size: 4.w,
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hospital,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (hospital != 'All Hospitals')
                          Text(
                            _getHospitalDetails(hospital),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? AppTheme.textSecondaryDark
                                          : AppTheme.textSecondaryLight,
                                    ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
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
    );
  }

  String _getHospitalDetails(String hospital) {
    switch (hospital) {
      case 'Dhaka Medical College':
        return 'Government • Multi-specialty';
      case 'Square Hospital':
        return 'Private • Premium care';
      case 'Birdem Hospital':
        return 'Specialized • Diabetes care';
      case 'Popular Medical College':
        return 'Private • Full service';
      case 'United Hospital':
        return 'Private • International standard';
      default:
        return 'Medical facility';
    }
  }
}
