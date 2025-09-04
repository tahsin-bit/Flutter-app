import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NavigationFooterWidget extends StatelessWidget {
  const NavigationFooterWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(children: [
      // Divider
      Container(
          height: 1,
          width: double.infinity,
          color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      SizedBox(height: 3.h),

      // Already have account section
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Already have an account?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight)),
        SizedBox(width: 2.w),
        GestureDetector(
            onTap: () {
              Navigator.pushReplacementNamed(context, '/login-screen');
            },
            child: Text('Sign In',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    fontWeight: FontWeight.w600))),
      ]),
      SizedBox(height: 2.h),

      // Register as donor section
      Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
              color: (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight)
                  .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                  width: 1)),
          child: Column(children: [
            CustomIconWidget(
                iconName: 'favorite',
                color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                size: 24),
            SizedBox(height: 2.h),
            Text('Want to save lives?',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            SizedBox(height: 1.h),
            Text('Register as a donor to help others in need',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight)),
            SizedBox(height: 2.h),
            SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(
                          context, '/donor-registration');
                    },
                    child: Text('Register as Donor'))),
          ])),
      SizedBox(height: 2.h),
    ]);
  }
}
