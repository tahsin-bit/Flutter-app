import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Widget for displaying individual conversation items in the messages list
class ConversationItemWidget extends StatelessWidget {
  final Map<String, dynamic> conversation;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const ConversationItemWidget({
    Key? key,
    required this.conversation,
    required this.onTap,
    this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isEmergency = conversation['is_emergency'] == true;
    final unreadCount = conversation['unread_count'] ?? 0;
    final hasUnread = unreadCount > 0;
    final lastMessageTime = conversation['last_message_at'] != null
        ? DateTime.parse(conversation['last_message_at'])
        : DateTime.now();

    return Container(
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: isEmergency
                ? Border.all(
                    color: Theme.of(context).colorScheme.error, width: 2)
                : null,
            boxShadow: [
              BoxShadow(
                  color: Theme.of(context).shadowColor.withAlpha(20),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ]),
        child: Material(
            color: Colors.transparent,
            child: InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Row(children: [
                      _buildProfileSection(context),
                      SizedBox(width: 12.w),
                      Expanded(child: _buildContentSection(context, hasUnread)),
                      SizedBox(width: 8.w),
                      _buildTrailingSection(
                          context, lastMessageTime, unreadCount, hasUnread),
                    ])))));
  }

  Widget _buildProfileSection(BuildContext context) {
    final isOnline = conversation['is_online'] ?? false;
    final avatarUrl = conversation['contact_avatar'] ?? '';

    return Stack(children: [
      Container(
          width: 52.w,
          height: 52.w,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withAlpha(51),
                  width: 1.5)),
          child: ClipOval(
              child: avatarUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: avatarUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          child: Icon(Icons.person,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              size: 24.sp)),
                      errorWidget: (context, url, error) => Container(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          child: Icon(Icons.person,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              size: 24.sp)))
                  : Container(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      child:
                          Icon(Icons.person, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 24.sp)))),
      Positioned(
          bottom: 2,
          right: 2,
          child: Container(
              width: 14.w,
              height: 14.w,
              decoration: BoxDecoration(
                  color: isOnline ? Colors.green : Colors.grey,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 2)))),
    ]);
  }

  Widget _buildContentSection(BuildContext context, bool hasUnread) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: Text(conversation['contact_name'] ?? 'Unknown Contact',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis)),
        SizedBox(width: 8.w),
        _buildBloodTypeBadge(context),
      ]),
      SizedBox(height: 4.h),
      Text(conversation['last_message'] ?? 'No messages yet',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: hasUnread ? FontWeight.w500 : FontWeight.w400,
              color: hasUnread
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.onSurfaceVariant),
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      SizedBox(height: 4.h),
      Text(conversation['user_type']?.toString().toUpperCase() ?? 'CONTACT',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5)),
    ]);
  }

  Widget _buildBloodTypeBadge(BuildContext context) {
    final bloodType = conversation['contact_blood_type'] ?? '';
    if (bloodType.isEmpty) return const SizedBox.shrink();

    return Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withAlpha(26)),
        child: Text(bloodType,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600)));
  }

  Widget _buildTrailingSection(BuildContext context, DateTime lastMessageTime,
      int unreadCount, bool hasUnread) {
    return Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Text(timeago.format(lastMessageTime, locale: 'en_short'),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: hasUnread
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: hasUnread ? FontWeight.w500 : FontWeight.w400)),
      SizedBox(height: 8.h),
      if (hasUnread)
        Container(
            constraints: BoxConstraints(minWidth: 20.w),
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            decoration:
                BoxDecoration(color: Theme.of(context).colorScheme.primary),
            child: Text(unreadCount > 99 ? '99+' : unreadCount.toString(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.w600),
                textAlign: TextAlign.center))
      else
        SizedBox(height: 16.h),
    ]);
  }
}
