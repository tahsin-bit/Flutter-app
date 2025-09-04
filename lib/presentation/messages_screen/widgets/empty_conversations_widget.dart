import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Widget displayed when there are no conversations
class EmptyConversationsWidget extends StatelessWidget {
  final String searchQuery;
  final VoidCallback? onRetry;

  const EmptyConversationsWidget({
    Key? key,
    required this.searchQuery,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isSearching = searchQuery.isNotEmpty;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withAlpha(77),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearching
                    ? Icons.search_off_rounded
                    : Icons.chat_bubble_outline_rounded,
                size: 60.sp,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              isSearching ? 'No conversations found' : 'No conversations yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              isSearching
                  ? 'Try adjusting your search terms or browse all conversations.'
                  : 'Start connecting with donors and recipients through the map or search features.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            if (isSearching)
              OutlinedButton.icon(
                onPressed: () {
                  // Clear search would be handled by parent widget
                },
                icon: Icon(Icons.clear_all_rounded, size: 18.sp),
                label: const Text('Clear Search'),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      // Navigate to map - would be handled by parent
                    },
                    icon: Icon(Icons.map_rounded, size: 18.sp),
                    label: const Text('Find on Map'),
                  ),
                  SizedBox(width: 16.w),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to search - would be handled by parent
                    },
                    icon: Icon(Icons.search_rounded, size: 18.sp),
                    label: const Text('Search'),
                  ),
                ],
              ),
            if (onRetry != null) ...[
              SizedBox(height: 16.h),
              TextButton.icon(
                onPressed: onRetry,
                icon: Icon(Icons.refresh_rounded, size: 18.sp),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
