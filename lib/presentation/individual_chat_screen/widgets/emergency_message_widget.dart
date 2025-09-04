import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Widget for displaying emergency blood request messages with special formatting
class EmergencyMessageWidget extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isFromCurrentUser;
  final VoidCallback? onCopyPhone;

  const EmergencyMessageWidget({
    Key? key,
    required this.message,
    required this.isFromCurrentUser,
    this.onCopyPhone,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final createdAt = DateTime.parse(message['created_at']);
    final isRead = message['is_read'] ?? false;

    return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        child: Row(
            mainAxisAlignment: isFromCurrentUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isFromCurrentUser) ...[
                SizedBox(width: 48.w),
                Expanded(child: _buildEmergencyContent(context)),
                SizedBox(width: 8.w),
                _buildReadIndicator(context, isRead),
              ] else ...[
                Expanded(child: _buildEmergencyContent(context)),
                SizedBox(width: 48.w),
              ],
            ]));
  }

  Widget _buildEmergencyContent(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Theme.of(context).colorScheme.error,
              Theme.of(context).colorScheme.error.withAlpha(204),
            ], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.only(),
            border: Border.all(
                color: Theme.of(context).colorScheme.error, width: 2),
            boxShadow: [
              BoxShadow(
                  color: Theme.of(context).colorScheme.error.withAlpha(77),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ]),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _buildEmergencyHeader(context),
          _buildEmergencyBody(context),
          _buildEmergencyActions(context),
        ]));
  }

  Widget _buildEmergencyHeader(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.error.withAlpha(51),
            borderRadius: BorderRadius.only()),
        child: Row(children: [
          Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onError,
                  shape: BoxShape.circle),
              child: Icon(Icons.emergency,
                  size: 16.sp, color: Theme.of(context).colorScheme.error)),
          SizedBox(width: 8.w),
          Expanded(
              child: Text('EMERGENCY BLOOD REQUEST',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5))),
          Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onError.withAlpha(51)),
              child: Text('URGENT',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                      fontWeight: FontWeight.w700))),
        ]));
  }

  Widget _buildEmergencyBody(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(message['content'] ?? '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onError,
                  fontWeight: FontWeight.w500,
                  height: 1.4)),
          SizedBox(height: 8.h),
          Row(children: [
            Icon(Icons.access_time,
                size: 14.sp,
                color: Theme.of(context).colorScheme.onError.withAlpha(204)),
            SizedBox(width: 4.w),
            Text(timeago.format(DateTime.parse(message['created_at'])),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onError.withAlpha(204),
                    fontWeight: FontWeight.w500)),
          ]),
        ]));
  }

  Widget _buildEmergencyActions(BuildContext context) {
    final metadata = message['metadata'] as Map<String, dynamic>?;
    final phoneNumber = metadata?['phone_number'];

    return Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onError.withAlpha(26),
            borderRadius: BorderRadius.only()),
        child: Row(children: [
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: onCopyPhone,
                  icon: Icon(Icons.copy,
                      size: 16.sp,
                      color: Theme.of(context).colorScheme.onError),
                  label: Text('Copy Contact',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onError,
                          fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: Theme.of(context).colorScheme.onError,
                          width: 1.5),
                      shape: RoundedRectangleBorder(),
                      padding: EdgeInsets.symmetric(vertical: 8.h)))),
          SizedBox(width: 8.w),
          Expanded(
              child: ElevatedButton.icon(
                  onPressed: () {
                    // Implement location sharing
                  },
                  icon: Icon(Icons.location_on,
                      size: 16.sp, color: Theme.of(context).colorScheme.error),
                  label: Text('Share Location',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.onError,
                      shape: RoundedRectangleBorder(),
                      padding: EdgeInsets.symmetric(vertical: 8.h)))),
        ]));
  }

  Widget _buildReadIndicator(BuildContext context, bool isRead) {
    return Padding(
        padding: EdgeInsets.only(bottom: 4.h),
        child: Icon(isRead ? Icons.done_all : Icons.done,
            size: 16.sp,
            color: isRead
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withAlpha(128)));
  }
}
