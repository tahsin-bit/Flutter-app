import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // HapticFeedback এর জন্য
import 'package:sizer/sizer.dart';
import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../routes/app_routes.dart'; // AppRoutes এর জন্য
import '../individual_chat_screen/individual_chat_screen.dart'; // chat_screen.dart ইম্পোর্ট করা হয়েছে

/// Donor Messages Screen - Centralized communication hub for donors and recipients
class DonorMessagesScreen extends StatefulWidget {
  const DonorMessagesScreen({Key? key}) : super(key: key);

  @override
  State<DonorMessagesScreen> createState() => _DonorMessagesScreenState();
}

class _DonorMessagesScreenState extends State<DonorMessagesScreen> {
  // মক কনভারসেশন ডেটা, ছবির সাথে মিলিয়ে তৈরি করা হয়েছে
  final List<Map<String, dynamic>> _conversations = [
    {
      "id": "conv1",
      "contact_name": "Tarek Monowar",
      "contact_blood_type": "A+",
      "last_message": "Hi I need A+ Blood",
      "time_ago": "1 min ago",
      "contact_avatar": "assets/images/patient_profile_1.png", // আপনার দেওয়া ছবির মতো প্লেসহোল্ডার
      "is_online": true,
      "user_type": "recipient",
      "is_read": false, // অপঠিত মেসেজ
    },
    {
      "id": "conv2",
      "contact_name": "Fahim Ahmed",
      "contact_blood_type": "B-",
      "last_message": "Can you donate tomorrow?",
      "time_ago": "5 min ago",
      "contact_avatar": "assets/images/patient_profile_2.png",
      "is_online": false,
      "user_type": "recipient",
      "is_read": true, // পঠিত মেসেজ
    },
    {
      "id": "conv3",
      "contact_name": "Nusrat Jahan",
      "contact_blood_type": "O+",
      "last_message": "I'm available for donation.",
      "time_ago": "10 min ago",
      "contact_avatar": "assets/images/patient_profile_3.png",
      "is_online": true,
      "user_type": "recipient",
      "is_read": false, // অপঠিত মেসেজ
    },
    {
      "id": "conv4",
      "contact_name": "Rahim Khan",
      "contact_blood_type": "AB+",
      "last_message": "Thanks for your help!",
      "time_ago": "15 min ago",
      "contact_avatar": "assets/images/patient_profile_4.png",
      "is_online": false,
      "user_type": "recipient",
      "is_read": true, // পঠিত মেসেজ
    },
    {
      "id": "conv5",
      "contact_name": "Ayesha Begum",
      "contact_blood_type": "A-",
      "last_message": "Are you free this evening?",
      "time_ago": "20 min ago",
      "contact_avatar": "assets/images/patient_profile_5.png",
      "is_online": true,
      "user_type": "recipient",
      "is_read": false, // অপঠিত মেসেজ
    },
    {
      "id": "conv6",
      "contact_name": "Kamal Hossain",
      "contact_blood_type": "B+",
      "last_message": "Got your request.",
      "time_ago": "30 min ago",
      "contact_avatar": "assets/images/patient_profile_6.png",
      "is_online": false,
      "user_type": "recipient",
      "is_read": true, // পঠিত মেসেজ
    },
    {
      "id": "conv7",
      "contact_name": "Sultana Razia",
      "contact_blood_type": "O-",
      "last_message": "I'm on my way.",
      "time_ago": "45 min ago",
      "contact_avatar": "assets/images/patient_profile_1.png",
      "is_online": true,
      "user_type": "recipient",
      "is_read": false, // অপঠিত মেসেজ
    },
    {
      "id": "conv8",
      "contact_name": "Jamal Uddin",
      "contact_blood_type": "AB-",
      "last_message": "See you soon!",
      "time_ago": "1 hour ago",
      "contact_avatar": "assets/images/patient_profile_2.png",
      "is_online": false,
      "user_type": "recipient",
      "is_read": true, // পঠিত মেসেজ
    },
  ];

  List<Map<String, dynamic>> _filteredConversations = [];
  bool _isLoading = false; // মক ডেটা লোড করার জন্য isLoading সবসয় false থাকবে
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredConversations = _conversations; // শুরুতে সব কনভারসেশন দেখাবে
    _searchController.addListener(_onSearchChanged); // সার্চ কন্ট্রোলারের সাথে লিসেনার যোগ করা হয়েছে
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged); // লিসেনার অপসারণ করা হয়েছে
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchConversations(_searchController.text);
  }

  void _searchConversations(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredConversations = _conversations;
      } else {
        _filteredConversations = _conversations.where((conversation) {
          final nameLower = conversation['contact_name'].toLowerCase();
          final bloodTypeLower = conversation['contact_blood_type'].toLowerCase();
          final queryLower = query.toLowerCase();
          return nameLower.contains(queryLower) || bloodTypeLower.contains(queryLower);
        }).toList();
      }
    });
  }

  void _openChat(Map<String, dynamic> conversation) {
    HapticFeedback.lightImpact(); // হালকা হ্যাপটিক ফিডব্যাক
    // মেসেজ পড়া হয়েছে হিসেবে চিহ্নিত করা
    setState(() {
      final index = _conversations.indexWhere((conv) => conv['id'] == conversation['id']);
      if (index != -1) {
        _conversations[index]['is_read'] = true;
      }
      // ফিল্টার করা লিস্টও আপডেট করা যাতে UI রিফ্রেশ হয়
      final filteredIndex = _filteredConversations.indexWhere((conv) => conv['id'] == conversation['id']);
      if (filteredIndex != -1) {
        _filteredConversations[filteredIndex]['is_read'] = true;
      }
    });
    // IndividualChatScreen এ নেভিগেট করা হচ্ছে
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IndividualChatScreen(
          conversationId: conversation['id'],
          contactName: conversation['contact_name'],
          contactBloodType: conversation['contact_blood_type'],
          contactAvatar: conversation['contact_avatar'],
          isOnline: conversation['is_online'] ?? false,
          userType: conversation['user_type'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    return Scaffold(
      backgroundColor: currentTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchSection(),
            Expanded(
              child: _isLoading
                  ? _buildLoadingState()
                  : _buildConversationsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h), // ছবির মতো প্যাডিং
      decoration: BoxDecoration(
        color: currentTheme.primaryColor, // ছবির মতো গাঢ় লাল
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8.w), // ছবির মতো গোলাকার কোণা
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 6.w), // সাদা ব্যাক আইকন
              ),
              SizedBox(width: 2.w),
              Text(
                'Massage', // ছবির মতো "Massage" টেক্সট
                style: currentTheme.textTheme.headlineMedium?.copyWith( // এখানে headlineMedium ব্যবহার করা হয়েছে
                  fontWeight: FontWeight.w700,
                  color: Colors.white, // সাদা টেক্সট
                  fontSize: 22.sp, // রেসপনসিভ ফন্ট সাইজ
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.only(left: 4.w), // "Chat With Recipients" এর জন্য বাম প্যাডিং
            child: Text(
              'Chat With Recipients', // ছবির মতো টেক্সট
              style: currentTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.white, // সাদা টেক্সট
                fontSize: 18.sp, // রেসপনসিভ ফন্ট সাইজ
              ),
            ),
          ),
          SizedBox(height: 1.h), // "Chat With Recipients" এর নিচে সামান্য স্পেস
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h), // ছবির মতো প্যাডিং
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by name or blood type...',
          hintStyle: currentTheme.textTheme.bodyLarge?.copyWith(
            color: currentTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
          ),
          prefixIcon: Icon(Icons.search, color: currentTheme.colorScheme.onSurfaceVariant, size: 5.w),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none, // বর্ডার সরিয়ে দেওয়া হয়েছে
          ),
          filled: true,
          fillColor: currentTheme.colorScheme.surfaceVariant.withOpacity(0.3), // হালকা ধূসর ব্যাকগ্রাউন্ড
          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        ),
        style: currentTheme.textTheme.bodyLarge,
      ),
    );
  }

  Widget _buildLoadingState() {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: currentTheme.primaryColor),
          SizedBox(height: 2.h),
          Text(
            'Loading conversations...',
            style: currentTheme.textTheme.bodyMedium?.copyWith(
              color: currentTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationsList() {
    if (_filteredConversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 20.w,
              color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
            SizedBox(height: 2.h),
            Text(
              _searchQuery.isEmpty ? 'No conversations yet.' : 'No results for "$_searchQuery"',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            if (_searchQuery.isNotEmpty)
              ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  _searchConversations('');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: Text('Clear Search'),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        // এখানে আপনার প্রকৃত ডেটা লোড করার লজিক থাকবে
        await Future.delayed(const Duration(seconds: 1)); // সিমুলেশন
        setState(() {
          // ডেটা রিফ্রেশ করুন যদি প্রয়োজন হয়
        });
      },
      color: Theme.of(context).primaryColor,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        itemCount: _filteredConversations.length,
        itemBuilder: (context, index) {
          final conversation = _filteredConversations[index];
          return _buildConversationItem(conversation);
        },
      ),
    );
  }

  // ছবির মতো কনভারসেশন আইটেম ডিজাইন
  Widget _buildConversationItem(Map<String, dynamic> conversation) {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    final bool isRead = conversation['is_read'] ?? true; // is_read না থাকলে true ধরা হবে

    return GestureDetector(
      onTap: () => _openChat(conversation),
      onLongPress: () => _showConversationOptions(conversation), // লং প্রেস অপশন
      child: Container(
        margin: EdgeInsets.only(bottom: 2.h), // ছবির মতো মার্জিন
        padding: EdgeInsets.all(3.w), // ছবির মতো প্যাডিং
        decoration: BoxDecoration(
          color: currentTheme.cardColor, // ছবির মতো সাদা ব্যাকগ্রাউন্ড
          borderRadius: BorderRadius.circular(16), // ছবির মতো গোলাকার কোণা
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05), // ছবির মতো শ্যাডো
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 8.w, // ছবির মতো সাইজ
                  backgroundImage: conversation['contact_avatar'] != null
                      ? AssetImage(conversation['contact_avatar'])
                      : null,
                  backgroundColor: currentTheme.primaryColor.withOpacity(0.1),
                  child: conversation['contact_avatar'] == null
                      ? Icon(Icons.person, size: 8.w, color: currentTheme.primaryColor)
                      : null,
                ),
                if (conversation['is_online'] == true)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 3.w, // অনলাইন ইন্ডিকেটরের সাইজ
                      height: 3.w,
                      decoration: BoxDecoration(
                        color: Colors.green, // অনলাইন হলে সবুজ
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 0.5.w),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 4.w), // ছবির মতো স্পেস
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation['contact_name'],
                    style: currentTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: isRead ? FontWeight.w600 : FontWeight.w800, // অপঠিত হলে বোল্ড
                      color: currentTheme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    conversation['last_message'],
                    style: currentTheme.textTheme.bodyMedium?.copyWith(
                      color: currentTheme.colorScheme.onSurfaceVariant,
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w600, // অপঠিত হলে বোল্ড
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    conversation['contact_blood_type'], // ব্লাড গ্রুপ যোগ করা হয়েছে
                    style: currentTheme.textTheme.bodySmall?.copyWith(
                      color: currentTheme.primaryColor, // ব্লাড গ্রুপ লাল রঙে
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              conversation['time_ago'],
              style: currentTheme.textTheme.bodySmall?.copyWith(
                color: currentTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConversationOptions(Map<String, dynamic> conversation) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8.w)), // ছবির মতো গোলাকার কোণা
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w), // ছবির মতো প্যাডিং
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10.w, // ছবির মতো হ্যান্ডেল
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            SizedBox(height: 2.h),
            _buildOptionTile(
              icon: Icons.mark_as_unread,
              title: 'Mark as unread',
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  final index = _conversations.indexWhere((conv) => conv['id'] == conversation['id']);
                  if (index != -1) {
                    _conversations[index]['is_read'] = false; // অপঠিত হিসেবে চিহ্নিত করা
                  }
                  final filteredIndex = _filteredConversations.indexWhere((conv) => conv['id'] == conversation['id']);
                  if (filteredIndex != -1) {
                    _filteredConversations[filteredIndex]['is_read'] = false;
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Marked as unread: ${conversation['contact_name']}')),
                );
                // Implement mark as unread functionality
              },
            ),
            _buildOptionTile(
              icon: Icons.delete_outline,
              title: 'Delete conversation',
              textColor: Theme.of(context).colorScheme.error,
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(conversation);
              },
            ),
            _buildOptionTile(
              icon: Icons.block,
              title: 'Block user',
              textColor: Theme.of(context).colorScheme.error,
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Blocked user: ${conversation['contact_name']}')),
                );
                // Implement block user functionality
              },
            ),
            _buildOptionTile(
              icon: Icons.report_outlined,
              title: 'Report inappropriate content',
              textColor: Theme.of(context).colorScheme.error,
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Reported user: ${conversation['contact_name']}')),
                );
                // Implement report functionality
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon,
          color: textColor ?? Theme.of(context).colorScheme.onSurface,
          size: 6.w), // রেসপনসিভ আইকন সাইজ
      title: Text(title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: textColor ?? Theme.of(context).colorScheme.onSurface)),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8), // ছবির মতো গোলাকার কোণা
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> conversation) {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Conversation',
          style: currentTheme.textTheme.titleLarge?.copyWith(
            color: currentTheme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this conversation with ${conversation['contact_name']}? This action cannot be undone.',
          style: currentTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: currentTheme.textTheme.labelLarge),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _conversations.removeWhere((conv) => conv['id'] == conversation['id']);
                _filteredConversations.removeWhere((conv) => conv['id'] == conversation['id']);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Conversation with ${conversation['contact_name']} deleted.'),
                  backgroundColor: currentTheme.colorScheme.error,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: currentTheme.colorScheme.error,
              textStyle: currentTheme.textTheme.labelLarge,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}