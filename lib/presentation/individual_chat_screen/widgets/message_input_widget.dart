import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Widget for message input with send button and additional actions
class MessageInputWidget extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSendMessage;
  final VoidCallback? onSendEmergency;
  final VoidCallback? onAttachment;
  final bool isTyping;
  final Function(bool)? onTypingChanged;

  const MessageInputWidget({
    Key? key,
    required this.controller,
    required this.onSendMessage,
    this.onSendEmergency,
    this.onAttachment,
    this.isTyping = false,
    this.onTypingChanged,
  }) : super(key: key);

  @override
  State<MessageInputWidget> createState() => _MessageInputWidgetState();
}

class _MessageInputWidgetState extends State<MessageInputWidget> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
      widget.onTypingChanged?.call(hasText);
    }
  }

  void _handleSend() {
    if (_hasText) {
      widget.onSendMessage();
      setState(() => _hasText = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      if (widget.onSendEmergency != null) _buildEmergencyButton(),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        if (widget.onAttachment != null) _buildAttachmentButton(),
        Expanded(child: _buildMessageInput()),
        SizedBox(width: 8.w),
        _buildSendButton(),
      ]),
    ]);
  }

  Widget _buildEmergencyButton() {
    return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        width: double.infinity,
        child: ElevatedButton.icon(
            onPressed: widget.onSendEmergency,
            icon: Icon(Icons.warning_rounded,
                size: 18.sp, color: Theme.of(context).colorScheme.onError),
            label: Text('Send Emergency Request',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onError,
                    fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder())));
  }

  Widget _buildAttachmentButton() {
    return Container(
        margin: EdgeInsets.only(right: 8.w, bottom: 8.h),
        child: IconButton(
            onPressed: widget.onAttachment,
            icon: Icon(Icons.attach_file_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 24.sp),
            style: IconButton.styleFrom(
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withAlpha(128),
                padding: EdgeInsets.all(12.w),
                shape: RoundedRectangleBorder())));
  }

  Widget _buildMessageInput() {
    return Container(
        constraints: BoxConstraints(maxHeight: 120.h),
        decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withAlpha(77),
            border: Border.all(
                color: Theme.of(context).colorScheme.outline.withAlpha(51),
                width: 1)),
        child: TextField(
            controller: widget.controller,
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h)),
            onSubmitted: (_) => _handleSend()));
  }

  Widget _buildSendButton() {
    return Container(
        margin: EdgeInsets.only(bottom: 8.h),
        child: Material(
            color: _hasText
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withAlpha(128),
            child: InkWell(
                onTap: _hasText ? _handleSend : null,
                child: Container(
                    width: 40.w,
                    height: 40.w,
                    alignment: Alignment.center,
                    child: Icon(Icons.send_rounded,
                        color: _hasText
                            ? Theme.of(context).colorScheme.onPrimary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 20.sp)))));
  }
}
