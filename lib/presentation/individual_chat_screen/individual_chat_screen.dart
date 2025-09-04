import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // HapticFeedback এর জন্য
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart'; // AppTheme এর জন্য

/// Individual Chat Screen - Direct communication interface between donors and recipients
class IndividualChatScreen extends StatefulWidget {
  final String conversationId;
  final String contactName;
  final String contactBloodType;
  final String? contactAvatar;
  final bool isOnline;
  final String userType;

  const IndividualChatScreen({
    Key? key,
    required this.conversationId,
    required this.contactName,
    required this.contactBloodType,
    this.contactAvatar,
    this.isOnline = false,
    this.userType = 'contact',
  }) : super(key: key);

  @override
  State<IndividualChatScreen> createState() => _IndividualChatScreenState();
}

class _IndividualChatScreenState extends State<IndividualChatScreen> {
  // মক মেসেজ ডেটা, ছবির সাথে মিলিয়ে তৈরি করা হয়েছে
  final List<Map<String, dynamic>> _messages = [
    {
      "sender_id": "other_user_id",
      "content": "Hi, i need A+ Blood.",
      "timestamp": DateTime.now().subtract(Duration(minutes: 5)),
      "message_type": "text",
    },
    {
      "sender_id": "current_user_id",
      "content": "Okay. send me your location",
      "timestamp": DateTime.now().subtract(Duration(minutes: 4)),
      "message_type": "text",
    },
    {
      "sender_id": "other_user_id",
      "content": "Location Shared",
      "timestamp": DateTime.now().subtract(Duration(minutes: 3)),
      "message_type": "location",
      "metadata": {
        "latitude": 23.75,
        "longitude": 90.38,
        "location_name": "Farmgait, Dhaka",
      },
    },
  ];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();

  bool _isTyping = false; // আপনার টাইপিং স্ট্যাটাস
  bool _isContactTyping = false; // ডোনারের টাইপিং স্ট্যাটাস

  @override
  void initState() {
    super.initState();
    // নতুন মেসেজ যোগ হলে স্বয়ংক্রিয়ভাবে নিচে স্ক্রল করার জন্য
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });

    // মেসেজ কন্ট্রোলারের লিসেনার যোগ করা হয়েছে আপনার টাইপিং স্ট্যাটাস আপডেট করার জন্য
    _messageController.addListener(_onMyTypingChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.removeListener(_onMyTypingChanged); // লিসেনার অপসারণ করা হয়েছে
    _messageController.dispose();
    super.dispose();
  }

  // আপনার টাইপিং স্ট্যাটাস পরিবর্তন হলে
  void _onMyTypingChanged() {
    final bool currentlyTyping = _messageController.text.isNotEmpty;
    if (_isTyping != currentlyTyping) {
      setState(() {
        _isTyping = currentlyTyping;
      });
      // এখানে আপনি আপনার টাইপিং স্ট্যাটাস সার্ভারে পাঠাতে পারেন (মক করা হয়েছে)
      print('My typing status changed to: $_isTyping');
    }
  }

  Future<void> _sendMessage({
    String? content,
    String messageType = 'text',
    Map<String, dynamic>? metadata,
  }) async {
    final messageContent = content ?? _messageController.text.trim();
    if (messageContent.isEmpty && messageType == 'text') return;

    setState(() {
      _messages.add({
        "sender_id": "current_user_id", // ধরে নেওয়া হয়েছে বর্তমান ব্যবহারকারী মেসেজ পাঠাচ্ছে
        "content": messageContent,
        "timestamp": DateTime.now(),
        "message_type": messageType,
        "metadata": metadata,
      });
      _isTyping = false; // মেসেজ পাঠানোর পর আপনার টাইপিং স্ট্যাটাস false হবে
    });

    _messageController.clear();
    _scrollToBottom();
    HapticFeedback.lightImpact(); // মেসেজ পাঠানোর পর হালকা হ্যাপটিক ফিডব্যাক

    // ডোনারের টাইপিং সিমুলেট করা
    setState(() {
      _isContactTyping = true;
    });
    await Future.delayed(const Duration(seconds: 2)); // ২ সেকেন্ড টাইপ করবে
    setState(() {
      _isContactTyping = false;
    });
    await Future.delayed(const Duration(seconds: 1)); // টাইপিং শেষ হওয়ার পর ১ সেকেন্ড বিরতি
    _scrollToBottom(); // নিশ্চিত করা হচ্ছে যে টাইপিং ইন্ডিকেটর চলে যাওয়ার পর স্ক্রল নিচে যায়
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating));
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2)));
  }

  void _showMap(double latitude, double longitude, String locationName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening map for $locationName (Lat: $latitude, Long: $longitude)'),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
      ),
    );
    // এখানে Google Maps বা অন্য ম্যাপ অ্যাপ খোলার লজিক যোগ করুন
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে

    return Scaffold(
      backgroundColor: currentTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildChatHeader(),
            Expanded(
              child: _messages.isEmpty ? _buildEmptyMessagesState() : _buildMessagesArea(),
            ),
            if (_isContactTyping) _buildTypingIndicator(), // ডোনার টাইপ করলে ইন্ডিকেটর দেখাবে
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildChatHeader() {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: currentTheme.primaryColor, // ছবির মতো গাঢ় লাল
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8.w),
          bottomRight: Radius.circular(8.w),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 6.w),
          ),
          SizedBox(width: 2.w),
          CircleAvatar(
            radius: 5.w,
            backgroundImage: widget.contactAvatar != null && widget.contactAvatar!.isNotEmpty
                ? AssetImage(widget.contactAvatar!)
                : null,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: widget.contactAvatar == null || widget.contactAvatar!.isEmpty
                ? Icon(Icons.person, size: 5.w, color: Colors.white)
                : null,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.contactName, // widget.contactName ব্যবহার করা হয়েছে
                  style: currentTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700, // ফন্ট ওয়েট বাড়ানো হয়েছে
                    color: Colors.white,
                    fontSize: 20.sp, // ফন্ট সাইজ বাড়ানো হয়েছে
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  widget.isOnline ? 'Online' : 'Offline', // widget.isOnline ব্যবহার করা হয়েছে
                  style: currentTheme.textTheme.bodySmall?.copyWith(
                    color: widget.isOnline ? Colors.greenAccent : Colors.white.withOpacity(0.7),
                    fontSize: 11.sp, // ফন্ট সাইজ সামান্য বাড়ানো হয়েছে
                    fontWeight: FontWeight.w500, // ফন্ট ওয়েট সামান্য বাড়ানো হয়েছে
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMessagesState() {
    final currentTheme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline,
              size: 20.w,
              color: currentTheme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
          SizedBox(height: 2.h),
          Text('Start a conversation',
              style: currentTheme.textTheme.titleMedium?.copyWith(
                  color: currentTheme.colorScheme.onSurfaceVariant)),
          SizedBox(height: 1.h),
          Text('Send a message to begin chatting with ${widget.contactName}', // widget.contactName ব্যবহার করা হয়েছে
              style: currentTheme.textTheme.bodyMedium?.copyWith(
                  color: currentTheme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildMessagesArea() {
    return ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          final message = _messages[index];
          final isFromCurrentUser = message['sender_id'] == "current_user_id";
          final messageType = message['message_type'] ?? 'text';

          if (messageType == 'location') {
            return _buildLocationMessageBubble(
              message: message,
              isFromCurrentUser: isFromCurrentUser,
              onViewMap: () {
                // Safely access metadata and its properties
                final double? latitude = message['metadata']?['latitude'];
                final double? longitude = message['metadata']?['longitude'];
                final String? locationName = message['metadata']?['location_name'];

                if (latitude != null && longitude != null && locationName != null) {
                  _showMap(
                    latitude,
                    longitude,
                    locationName,
                  );
                } else {
                  // Handle case where metadata is incomplete or null
                  _showErrorSnackBar('Location data is incomplete for this message.');
                }
              },
            );
          } else {
            return _buildMessageBubble(
              message: message,
              isFromCurrentUser: isFromCurrentUser,
            );
          }
        });
  }

  // নতুন টাইপিং ইন্ডিকেটর উইজেট
  Widget _buildTypingIndicator() {
    final currentTheme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '${widget.contactName} is typing...',
          style: currentTheme.textTheme.bodySmall?.copyWith(
            color: currentTheme.colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    return Container(
      padding: EdgeInsets.all(4.w), // ছবির মতো প্যাডিং
      decoration: BoxDecoration(
        color: currentTheme.scaffoldBackgroundColor, // ছবির মতো সাদা ব্যাকগ্রাউন্ড
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Write a message....',
                hintStyle: currentTheme.textTheme.bodyLarge?.copyWith(
                  color: currentTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.w), // ছবির মতো গোলাকার
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: currentTheme.colorScheme.surfaceVariant.withOpacity(0.3), // হালকা ধূসর ব্যাকগ্রাউন্ড
                contentPadding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                suffixIcon: IconButton(
                  icon: Icon(Icons.send, color: currentTheme.primaryColor, size: 6.w), // সেন্ড আইকন
                  onPressed: () => _sendMessage(),
                ),
              ),
              style: currentTheme.textTheme.bodyLarge,
              onSubmitted: (value) => _sendMessage(), // এন্টার চাপলে মেসেজ পাঠানোর জন্য
            ),
          ),
          SizedBox(width: 2.w),
          Container(
            width: 12.w, // লোকেশন আইকনের জন্য গোলাকার কন্টেইনার
            height: 12.w,
            decoration: BoxDecoration(
              color: currentTheme.primaryColor, // লাল ব্যাকগ্রাউন্ড
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.location_on, color: Colors.white, size: 6.w), // লোকেশন আইকন
              onPressed: () {
                // মক লোকেশন ডেটা সহ মেসেজ পাঠানো
                _sendMessage(
                  content: "Location Shared",
                  messageType: "location",
                  metadata: {
                    "latitude": 23.75,
                    "longitude": 90.38,
                    "location_name": "Farmgait, Dhaka",
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ছবির মতো মেসেজ বাবল ডিজাইন
  Widget _buildMessageBubble({
    required Map<String, dynamic> message,
    required bool isFromCurrentUser,
  }) {
    final currentTheme = Theme.of(context);
    return Align(
      alignment: isFromCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 2.w),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: isFromCurrentUser
              ? currentTheme.primaryColor // প্রেরকের মেসেজ লাল
              : currentTheme.cardColor, // প্রাপকের মেসেজ সাদা/ধূসর
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isFromCurrentUser ? 16 : 0),
            topRight: Radius.circular(isFromCurrentUser ? 0 : 16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isFromCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message['content'],
              style: currentTheme.textTheme.bodyMedium?.copyWith(
                color: isFromCurrentUser ? Colors.white : currentTheme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              // টাইমস্ট্যাম্পকে ফরম্যাট করা
              '${(message['timestamp'] as DateTime).hour.toString().padLeft(2, '0')}:${(message['timestamp'] as DateTime).minute.toString().padLeft(2, '0')} ${((message['timestamp'] as DateTime).hour < 12) ? 'AM' : 'PM'}',
              style: currentTheme.textTheme.bodySmall?.copyWith(
                color: isFromCurrentUser ? Colors.white.withOpacity(0.7) : currentTheme.colorScheme.onSurface.withOpacity(0.7),
                fontSize: 8.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ছবির মতো লোকেশন মেসেজ বাবল ডিজাইন
  Widget _buildLocationMessageBubble({
    required Map<String, dynamic> message,
    required bool isFromCurrentUser,
    required VoidCallback onViewMap,
  }) {
    final currentTheme = Theme.of(context);
    return Align(
      alignment: isFromCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 2.w),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isFromCurrentUser
              ? currentTheme.primaryColor // প্রেরকের মেসেজ লাল
              : currentTheme.cardColor, // প্রাপকের মেসেজ সাদা/ধূসর
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isFromCurrentUser ? 16 : 0),
            topRight: Radius.circular(isFromCurrentUser ? 0 : 16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on,
                  color: isFromCurrentUser ? Colors.white : currentTheme.primaryColor,
                  size: 6.w,
                ),
                SizedBox(width: 2.w),
                Text(
                  message['content'], // "Location Shared"
                  style: currentTheme.textTheme.bodyMedium?.copyWith(
                    color: isFromCurrentUser ? Colors.white : currentTheme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            SizedBox(
              width: 30.w, // বাটনটির প্রস্থ নিয়ন্ত্রণ করা হয়েছে
              child: ElevatedButton(
                onPressed: onViewMap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFromCurrentUser ? Colors.white.withOpacity(0.2) : currentTheme.primaryColor,
                  foregroundColor: isFromCurrentUser ? Colors.white : currentTheme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                ),
                child: Text(
                  'View Map',
                  style: currentTheme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              // টাইমস্ট্যাম্পকে ফরম্যাট করা
              '${(message['timestamp'] as DateTime).hour.toString().padLeft(2, '0')}:${(message['timestamp'] as DateTime).minute.toString().padLeft(2, '0')} ${((message['timestamp'] as DateTime).hour < 12) ? 'AM' : 'PM'}',
              style: currentTheme.textTheme.bodySmall?.copyWith(
                color: isFromCurrentUser ? Colors.white.withOpacity(0.7) : currentTheme.colorScheme.onSurface.withOpacity(0.7),
                fontSize: 8.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
