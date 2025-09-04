import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago;


/// Widget for displaying individual message bubbles in chat
class MessageBubbleWidget extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isFromCurrentUser;
  final VoidCallback? onCopyText;
  final VoidCallback? onCopyPhone;

  const MessageBubbleWidget({
    Key? key,
    required this.message,
    required this.isFromCurrentUser,
    this.onCopyText,
    this.onCopyPhone,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final messageType = message['message_type'] ?? 'text';
    final createdAt = DateTime.parse(message['created_at']);
    final isRead = message['is_read'] ?? false;

    return Container(
        margin: EdgeInsets.only(bottom: 8.h),
        child: Row(
            mainAxisAlignment: isFromCurrentUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isFromCurrentUser) ...[
                SizedBox(width: 48.w),
                Expanded(child: _buildMessageContent(context, messageType)),
                SizedBox(width: 8.w),
                _buildReadIndicator(context, isRead),
              ] else ...[
                Expanded(child: _buildMessageContent(context, messageType)),
                SizedBox(width: 48.w),
              ],
            ]));
  }

  Widget _buildMessageContent(BuildContext context, String messageType) {
    return GestureDetector(
        onLongPress: () => _showMessageOptions(context),
        child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
                color: isFromCurrentUser
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.only(),
                boxShadow: [
                  BoxShadow(
                      color: Theme.of(context).shadowColor.withAlpha(26),
                      blurRadius: 4,
                      offset: const Offset(0, 2)),
                ]),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (messageType == 'contact')
                _buildContactMessage(context)
              else
                _buildTextMessage(context),
              SizedBox(height: 4.h),
              _buildTimestamp(context),
            ])));
  }

  Widget _buildTextMessage(BuildContext context) {
    return Text(message['content'] ?? '',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isFromCurrentUser
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            height: 1.4));
  }

  Widget _buildContactMessage(BuildContext context) {
    final metadata = message['metadata'] as Map<String, dynamic>?;
    final phoneNumber = metadata?['phone_number'] ?? '';
    final contactName = metadata?['contact_name'] ?? 'Contact';

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
                color: (isFromCurrentUser
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.primary)
                    .withAlpha(51)),
            child: Icon(Icons.contact_phone,
                size: 16.sp,
                color: isFromCurrentUser
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.primary)),
        SizedBox(width: 8.w),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(contactName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isFromCurrentUser
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600)),
          if (phoneNumber.isNotEmpty)
            Text(phoneNumber,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: (isFromCurrentUser
                            ? Theme.of(context).colorScheme.onPrimary
                            : Theme.of(context).colorScheme.onSurfaceVariant)
                        .withAlpha(204))),
        ])),
        IconButton(
            onPressed: onCopyPhone,
            icon: Icon(Icons.copy,
                size: 16.sp,
                color: isFromCurrentUser
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant),
            padding: EdgeInsets.all(4.w),
            constraints: BoxConstraints()),
      ]),
      if (message['content']?.isNotEmpty == true) ...[
        SizedBox(height: 8.h),
        Text(message['content'],
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isFromCurrentUser
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4)),
      ],
    ]);
  }

  Widget _buildTimestamp(BuildContext context) {
    final createdAt = DateTime.parse(message['created_at']);

    return Text(timeago.format(createdAt, locale: 'en_short'),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: (isFromCurrentUser
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant)
                .withAlpha(179)));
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

  void _showMessageOptions(BuildContext context) {
    showModalBottomSheet(
        context: context,
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical()),
        builder: (context) => Container(
            padding: EdgeInsets.all(20.w),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant
                          .withAlpha(77))),
              SizedBox(height: 20.h),
              ListTile(
                  leading: Icon(Icons.copy, size: 24.sp),
                  title: Text('Copy message'),
                  onTap: () {
                    Navigator.pop(context);
                    onCopyText?.call();
                  }),
              if (message['message_type'] == 'contact' && onCopyPhone != null)
                ListTile(
                    leading: Icon(Icons.phone, size: 24.sp),
                    title: Text('Copy phone number'),
                    onTap: () {
                      Navigator.pop(context);
                      onCopyPhone?.call();
                    }),
              if (!isFromCurrentUser)
                ListTile(
                    leading: Icon(Icons.report_outlined,
                        size: 24.sp,
                        color: Theme.of(context).colorScheme.error),
                    title: Text('Report message',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                    onTap: () {
                      Navigator.pop(context);
                      // Implement report functionality
                    }),
            ])));
  }
}
