import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago; // For timeago.format
import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
// import '../messages_screen/messages_screen.dart'; // Individual chat screen - no longer needed directly here

class DonorNotificationPage extends StatefulWidget { // Class name changed
  const DonorNotificationPage({Key? key}) : super(key: key);

  @override
  State<DonorNotificationPage> createState() => _DonorNotificationPageState(); // State class name changed
}

class _DonorNotificationPageState extends State<DonorNotificationPage> // State class name changed
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock notification data, ছবির সাথে মিলিয়ে আপডেট করা হয়েছে
  final List<Map<String, dynamic>> _allNotifications = [
    {
      "id": 1,
      "senderName": "Tahsin Ibne Ismail",
      "message": "Wants to massage you", // Changed to match image
      "profileImage": "assets/images/recipient_profile_1.png", // donor changed to recipient
      "time": DateTime.now().subtract(Duration(minutes: 1)),
      "isRead": false, // Unread notification
    },
    {
      "id": 2,
      "senderName": "Tahsin Ibne Ismail",
      "message": "Need Emergency Blood", // Changed to match image
      "profileImage": "assets/images/recipient_profile_2.png", // donor changed to recipient
      "time": DateTime.now().subtract(Duration(minutes: 5)),
      "isRead": true, // Read notification
    },
    {
      "id": 3,
      "senderName": "Tahsin Ibne Ismail",
      "message": "Wants to massage you", // Changed to match image
      "profileImage": "assets/images/recipient_profile_3.png", // donor changed to recipient
      "time": DateTime.now().subtract(Duration(hours: 1)),
      "isRead": true, // Read notification
    },
    {
      "id": 4,
      "senderName": "Fahim Ahmed",
      "message": "Your request for A+ blood has been accepted.",
      "profileImage": "assets/images/recipient_profile_4.png", // donor changed to recipient
      "time": DateTime.now().subtract(Duration(days: 1)),
      "isRead": false,
    },
    {
      "id": 5,
      "senderName": "Nusrat Jahan",
      "message": "New donor available near your location.", // This message makes sense for donor view
      "profileImage": "assets/images/recipient_profile_5.png", // donor changed to recipient
      "time": DateTime.now().subtract(Duration(days: 2)),
      "isRead": true,
    },
  ];

  List<Map<String, dynamic>> _unreadNotifications = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _filterUnreadNotifications();
    _tabController.addListener(_handleTabSelection);
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  void _filterUnreadNotifications() {
    setState(() {
      _unreadNotifications = _allNotifications.where((n) => !n['isRead']).toList();
    });
  }

  void _handleTabSelection() {
    setState(() {
      // Rebuild the tab content when tab changes
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.primaryColor, // গাঢ় লাল অ্যাপ বার
        foregroundColor: Colors.white, // আইকন এবং টেক্সটের রঙ সাদা
        title: Text(
          'Notification', // ছবির মতো 'Notification'
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),

        bottom: PreferredSize(
          preferredSize: Size.fromHeight(8.h), // ট্যাবের উচ্চতা
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h), // ছবির মতো মার্জিন
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2), // হালকা সাদা ব্যাকগ্রাউন্ড
              borderRadius: BorderRadius.circular(12), // গোলাকার কোণা
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white, // নির্বাচিত ট্যাবের জন্য সাদা ব্যাকগ্রাউন্ড
              ),
              labelColor: AppTheme.lightTheme.primaryColor, // নির্বাচিত ট্যাবের টেক্সট রঙ
              unselectedLabelColor: Colors.white, // অ-নির্বাচিত ট্যাবের টেক্সট রঙ
              labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14.sp, // লেখার আকার বাড়ানো হয়েছে
              ),
              unselectedLabelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 14.sp, // লেখার আকার বাড়ানো হয়েছে
              ),
              tabs: [
                Tab(text: 'All'),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Unread'),
                      if (_unreadNotifications.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(left: 1.w),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.5.h),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.primaryColor, // লাল ব্যাকগ্রাউন্ড
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_unreadNotifications.length}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotificationList(_allNotifications),
          _buildNotificationList(_unreadNotifications),
        ],
      ),
    );
  }

  Widget _buildNotificationList(List<Map<String, dynamic>> notifications) {
    if (notifications.isEmpty) {
      return Center(
        child: Text(
          'No notifications yet.',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(4.w),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notification = notifications[index];
        final bool isRead = notification['isRead'] ?? false;

        return GestureDetector(
          onTap: () {
            // নোটিফিকেশনে ট্যাপ করলে কি হবে সেই লজিক এখানে যোগ করুন
            // যেমন, নোটিফিকেশনকে পঠিত হিসেবে চিহ্নিত করা
            setState(() {
              final originalIndex = _allNotifications.indexWhere((n) => n['id'] == notification['id']);
              if (originalIndex != -1) {
                _allNotifications[originalIndex]['isRead'] = true;
              }
              _filterUnreadNotifications(); // Unread তালিকা আপডেট করা
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Notification tapped: ${notification['message']}')),
            );
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 2.h),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isRead
                  ? Theme.of(context).cardColor // পঠিত হলে সাদা ব্যাকগ্রাউন্ড
                  : Theme.of(context).primaryColor.withOpacity(0.1), // অপঠিত হলে হালকা লাল ব্যাকগ্রাউন্ড
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 8.w,
                  backgroundColor: AppTheme.lightTheme.primaryColor.withOpacity(0.1),
                  backgroundImage: notification['profileImage'] != null
                      ? AssetImage(notification['profileImage'])
                      : null,
                  child: notification['profileImage'] == null
                      ? Icon(Icons.person, size: 8.w, color: AppTheme.lightTheme.primaryColor)
                      : null,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification['senderName'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        notification['message'],
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: notification['message'] == "Need Emergency Blood" ? FontWeight.bold : FontWeight.normal, // "Need Emergency Blood" বোল্ড করা হয়েছে
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 2.w),
                Text(
                  timeago.format(notification['time'], locale: 'en_short'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 9.sp,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}