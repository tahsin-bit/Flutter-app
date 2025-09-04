import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmptyDonorsWidget extends StatelessWidget {
  const EmptyDonorsWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Empty State Icon
          Container(
            width: 25.w,
            height: 25.w,
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.textSecondaryDark.withValues(alpha: 0.1)
                  : AppTheme.textSecondaryLight.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'person_search',
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
                size: 12.w,
              ),
            ),
          ),

          SizedBox(height: 3.h),

          // Title
          Text(
            'No Donors Found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
          ),

          SizedBox(height: 1.h),

          // Description
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Text(
              'No donors match your current search criteria. Try adjusting your filters or expanding your search area.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                  ),
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(height: 4.h),

          // Suggestions
          Container(
            margin: EdgeInsets.symmetric(horizontal: 8.w),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Try these suggestions:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                SizedBox(height: 2.h),
                _buildSuggestion(
                  context,
                  'Expand your search area to 50km',
                  'location_on',
                  isDark,
                ),
                _buildSuggestion(
                  context,
                  'Search for all blood types',
                  'bloodtype',
                  isDark,
                ),
                _buildSuggestion(
                  context,
                  'Include inactive donors',
                  'person_add',
                  isDark,
                ),
                _buildSuggestion(
                  context,
                  'Clear all search filters',
                  'filter_list_off',
                  isDark,
                ),
              ],
            ),
          ),

          SizedBox(height: 4.h),

          // Refresh Button
          ElevatedButton.icon(
            onPressed: () {
              // This would typically refresh the search
            },
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: Colors.white,
              size: 5.w,
            ),
            label: Text('Refresh Search'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestion(
      BuildContext context, String text, String iconName, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
            size: 4.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
