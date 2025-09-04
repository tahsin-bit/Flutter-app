import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Clipboard এর জন্য
import 'package:roktalap/presentation/recipient_dashboard/widgets/curved_bottom_navigation.dart';
import 'package:sizer/sizer.dart';
import 'package:geolocator/geolocator.dart'; // geolocator re-added for real location
import 'package:dots_indicator/dots_indicator.dart'; // Add dots_indicator for carousel
import 'dart:async'; // Timer এর জন্য
import 'package:timeago/timeago.dart' as timeago; // For timeago.format
import 'package:url_launcher/url_launcher.dart'; // For making phone calls

import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import '../../widgets/custom_image_widget.dart'; // CustomImageWidget এর জন্য
import '../find_donors_screen/find_donors_screen.dart'; // FindDonorsScreen ইম্পোর্ট করা হয়েছে
import '../find_donors_screen/widgets/donor_profile_card_widget.dart';
import '../find_donors_screen/widgets/donor_profile_modal_widget.dart';
import '../recipient_profile_page/recipient_profile_page.dart'; // RecipientProfilePage ইম্পোর্ট করা হয়েছে
import '../recipient_settings_page/recipient_settings_page.dart'; // RecipientSettingsPage ইম্পোর্ট করা হয়েছে
import '../messages_screen/messages_screen.dart'; // MessagesScreen ইম্পোর্ট করা হয়েছে (আপনার অনুরোধ অনুযায়ী)
import '../notification_page/notification_page.dart'; // NotificationPage ইম্পোর্ট করা হয়েছে
import '../../routes/app_routes.dart'; // AppRoutes ইম্পোর্ট করা হয়েছে
import '../donor_profile_page/donor_profile_page.dart'; // New DonorProfilePage import
// DonorProfileCardWidget for Nearby Donors
import '../../widgets/donor_profile_modal_widget.dart'; // DonorProfileModalWidget ইম্পোর্ট করা হয়েছে
import '../recipient_map_page/recipient_map_page.dart'; // New: RecipientMapPage ইম্পোর্ট করা হয়েছে

// Placeholder widgets for components that were part of the combined dashboard
// These are no longer used in the recipient-only dashboard and are kept as empty containers.
class BloodRequestCardWidget extends StatelessWidget {
  final Map<String, dynamic> requestData;
  final VoidCallback onAccept;
  final VoidCallback onViewDetails;

  const BloodRequestCardWidget({
    Key? key,
    required this.requestData,
    required this.onAccept,
    required this.onViewDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(); // This widget is no longer used in recipient-only dashboard
  }
}

class DonationHistoryWidget extends StatelessWidget {
  final List<Map<String, dynamic>> historyData;
  final VoidCallback onUploadCertificate;

  const DonationHistoryWidget({
    Key? key,
    required this.historyData,
    required this.onUploadCertificate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(); // This widget is no longer used in recipient-only dashboard
  }
}

class RecipientDashboard extends StatefulWidget {
  const RecipientDashboard({Key? key}) : super(key: key);

  @override
  State<RecipientDashboard> createState() => _RecipientDashboardState();
}

class _RecipientDashboardState extends State<RecipientDashboard>
    with TickerProviderStateMixin {
  int _currentTabIndex = 0;
  late TabController _tabController;
  PageController _pageController = PageController(); // Carousel এর জন্য PageController
  int _currentPage = 0; // Carousel এর বর্তমান পেজ
  Timer? _timer; // Auto-slide এর জন্য Timer

  // Combined User Data (from HomeDashboard and RecipientDashboard)
  String _userName = "Tahsin Ibne Ismail"; // ব্যবহারকারীর নাম
  String _userBloodGroup = "B+"; // ব্যবহারকারীর ব্লাড গ্রুপ
  String _userPhone = "0123456789"; // ব্যবহারকারীর ফোন নম্বর
  String _userEmail = "abc@gmail.com"; // ব্যবহারকারীর ইমেইল
  String _userZila = "Lakshmipur";
  String _userUpazila = "Lakshmipur";
  String _userDivision = "Chattogram";
  String _userCountry = "Bangladesh";
  String _userAbout = "I am a dedicated recipient looking for blood donors."; // ব্যবহারকারীর অ্যাবাউট সেকশন
  String _userType = 'recipient'; // Mock user type - fixed to 'recipient'

  bool _isRefreshing = false; // For RefreshIndicator

  // Updated mock data for nearby donors (from RecipientDashboard, more detailed)
  final List<Map<String, dynamic>> _nearbyDonors = [
    {
      "id": '1',
      "name": "Tarek Monowar",
      "bloodType": "A+",
      "location": "Farmgait, Dhaka-1215",
      "avatar": "assets/images/donor_profile_1.png",
      "isVerified": true,
      "phone": "+8801712345678",
      "email": "tarek.monowar@example.com",
      "totalDonations": 1,
      "lastDonation": DateTime(2025, 5, 25),
      "about": "Dedicated blood donor committed to saving lives.",
      "zila": "Dhaka",
      "upazila": "Dhanmondi",
      "division": "Dhaka Division",
      "country": "Bangladesh",
      "rating": 4.9,
      "reviews": [
        {'rating': 5, 'comment': 'Very reliable and helpful donor'},
        {'rating': 5, 'comment': 'Responded quickly during emergency'}
      ],
      "lastActive": DateTime.now().subtract(Duration(minutes: 15)),
      "distance": 2.3,
      "isActive": true, // Added for consistency
    },
    {
      "id": '2',
      "name": "Fahim Ahmed",
      "bloodType": "B-",
      "location": "Mirpur, Dhaka-1216",
      "avatar": "assets/images/donor_profile_2.png",
      "isVerified": false,
      "phone": "+8801987654321",
      "email": "fahim.ahmed@example.com",
      "totalDonations": 3,
      "lastDonation": DateTime(2025, 6, 10),
      "about": "Regular donor passionate about helping others in need.",
      "zila": "Dhaka",
      "upazila": "Mirpur",
      "division": "Dhaka Division",
      "country": "Bangladesh",
      "rating": 3.8,
      "reviews": [
        {'rating': 5, 'comment': 'Amazing person, very caring'},
        {'rating': 4, 'comment': 'Great communication'}
      ],
      "lastActive": DateTime.now().subtract(Duration(hours: 2)),
      "distance": 3.7,
      "isActive": true, // Added for consistency
    },
    {
      "id": '3',
      "name": "Nusrat Jahan",
      "bloodType": "O+",
      "location": "Gulshan, Dhaka-1212",
      "avatar": "assets/images/donor_profile_3.png",
      "isVerified": true,
      "phone": "+8801555666777",
      "email": "nusrat.jahan@example.com",
      "totalDonations": 2,
      "lastDonation": DateTime(2025, 7, 01),
      "about": "Always ready to help those in need.",
      "zila": "Dhaka",
      "upazila": "Gulshan",
      "division": "Dhaka Division",
      "country": "Bangladesh",
      "rating": 5.0,
      "reviews": [
        {'rating': 5, 'comment': 'Very experienced and professional'},
        {'rating': 4, 'comment': 'Helped during critical time'}
      ],
      "lastActive": DateTime.now().subtract(Duration(days: 3)),
      "distance": 5.2,
      "isActive": false, // Added for consistency
    }
  ];

  // Updated mock data for active donors (from RecipientDashboard)
  final List<Map<String, dynamic>> _activeDonors = [
    {
      "id": '101',
      "name": "Dr. Ahmed Rahman",
      "bloodType": "O+",
      "location": "Dhaka Medical College",
      "isChattedWith": true,
      "avatar": "assets/images/donor_profile_4.png",
      "isVerified": true,
      "phone": "+8801712345678",
      "email": "ahmed.rahman@example.com",
      "totalDonations": 5,
      "lastDonation": DateTime(2025, 4, 15),
      "about": "Experienced doctor and regular blood donor.",
      "zila": "Dhaka",
      "upazila": "Shahbag",
      "division": "Dhaka Division",
      "country": "Bangladesh",
      "rating": 4.9,
      "reviews": [
        {'rating': 5, 'comment': 'Very reliable and helpful donor'},
        {'rating': 4, 'comment': 'Always ready to help'},
      ],
      "lastActive": DateTime.now().subtract(Duration(minutes: 15)),
      "distance": 1.5,
      "isActive": true,
    },
    {
      "id": '102',
      "name": "Fatima Khatun",
      "bloodType": "O+",
      "location": "Gulshan, Dhaka",
      "isChattedWith": true,
      "avatar": "assets/images/donor_profile_5.png",
      "isVerified": false,
      "phone": "+8801987654321",
      "email": "fatima.khatun@example.com",
      "totalDonations": 1,
      "lastDonation": DateTime(2025, 7, 20),
      "about": "Passionate about helping others in need.",
      "zila": "Dhaka",
      "upazila": "Gulshan",
      "division": "Dhaka Division",
      "country": "Bangladesh",
      "rating": 4.0,
      "reviews": [
        {'rating': 4, 'comment': 'Quick response and very kind'},
      ],
      "lastActive": DateTime.now().subtract(Duration(hours: 2)),
      "distance": 3.0,
      "isActive": true,
    },
    {
      "id": '103',
      "name": "Mohammad Ali",
      "bloodType": "O+",
      "location": "Dhanmondi, Dhaka",
      "isChattedWith": false,
      "avatar": "assets/images/donor_profile_6.png",
      "isVerified": true,
      "phone": "+8801555666777",
      "email": "mohammad.ali@example.com",
      "totalDonations": 2,
      "lastDonation": DateTime(2025, 6, 5),
      "about": "Always ready to help those in need.",
      "zila": "Dhaka",
      "upazila": "Dhanmondi",
      "division": "Dhaka Division",
      "country": "Bangladesh",
      "rating": 4.7,
      "reviews": [
        {'rating': 5, 'comment': 'Very professional and helpful'},
        {'rating': 4, 'comment': 'Great communication skills'},
      ],
      "lastActive": DateTime.now().subtract(Duration(days: 3)),
      "distance": 2.8,
      "isActive": true,
    }
  ];

  String _currentLocation = "Fetching location..."; // Initial state for location
  String _googleMapsApiKey = "AIzaSyCDsm3RSogOBs3DIonQ38BfRPSe4ChMA10"; // আপনার দেওয়া API Key

  // Welcome card content for carousel (Updated with new image paths)
  final List<Map<String, dynamic>> _welcomeCards = [
    {
      'image': 'assets/images/unique.png',
      'title': 'Find blood donors near you',
      'subtitle': 'Connect with verified donors in your area and get the help you need, fast.',
    },
    {
      'image': 'assets/images/img_1.png',
      'title': 'Emergency Blood Request',
      'subtitle': 'Send urgent requests to nearby donors with a single tap. Help is just a click away.',
    },
    {
      'image': 'assets/images/img.png',
      'title': 'Track Your Donations',
      'subtitle': 'Keep a record of your blood donation history and see your impact on the community.',
    },
  ];


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this); // 5টি ট্যাব: Home, Map, Find Donors, Profile, Settings
    _determinePosition(); // Fetch real location on init

    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });

    // Auto-slide setup
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_pageController.hasClients) {
        if (_currentPage < _welcomeCards.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose(); // PageController ডিসপোজ করা হয়েছে
    _timer?.cancel(); // Timer ডিসপোজ করা হয়েছে
    super.dispose();
  }

  // Function to get current location using geolocator and mock a readable address
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _currentLocation = 'Location services are disabled.';
      });
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _currentLocation = 'Location permissions are denied';
        });
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _currentLocation = 'Location permissions are permanently denied, we cannot request permissions.';
      });
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      // Mock a readable address based on the current location (for demonstration)
      // In a real app, you would use a geocoding API (e.g., Google Geocoding API)
      // to convert these coordinates into a human-readable address.
      if (position.latitude > 23.7 && position.latitude < 23.8 && position.longitude > 90.3 && position.longitude < 90.4) {
        _currentLocation = 'Dhaka, Bangladesh (GPS)';
      } else if (position.latitude > 22.3 && position.latitude < 22.4 && position.longitude > 91.7 && position.longitude < 91.8) {
        _currentLocation = 'Chittagong, Bangladesh (GPS)';
      } else {
        _currentLocation = 'Your Current Location (GPS)'; // Generic message
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    // ThemeProvider থেকে থিম ডেটা নেওয়া হচ্ছে
    final currentTheme = Theme.of(context);

    return Scaffold(
      backgroundColor: currentTheme.scaffoldBackgroundColor, // থিম অনুযায়ী সাদা ব্যাকগ্রাউন্ড
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          physics: const NeverScrollableScrollPhysics(), // ট্যাবের মাধ্যমে সোয়াইপ বন্ধ করা হয়েছে
          children: [
            _buildDashboardTab(),
            const RecipientMapPage(), // New: Using RecipientMapPage
            const FindDonorsScreen(), // FindDonorsScreen এখানে যোগ করা হয়েছে
            const RecipientProfilePage(), // নতুন প্রোফাইল পেজ যোগ করা হয়েছে
            const RecipientSettingsPage(), // RecipientSettingsPage এখানে যোগ করা হয়েছে
          ],
        ),
      ),
      bottomNavigationBar: CurvedBottomNavigation(
        currentIndex: _currentTabIndex,
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
          });
          _tabController.animateTo(index);
        }, items: [],
      ),
    );
  }

  Widget _buildDashboardTab() {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(), // Header Section re-added
            SizedBox(height: 2.h), // Add some initial spacing

            // Welcome Card with Carousel (Updated with image backgrounds)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Container(
                width: double.infinity,
                height: 20.h, // স্লাইডারের উচ্চতা
                decoration: BoxDecoration(
                  color: currentTheme.primaryColor, // গাঢ় লাল (ফলব্যাক)
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: _welcomeCards.length,
                      itemBuilder: (context, index) {
                        final cardData = _welcomeCards[index];
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            image: DecorationImage(
                              image: AssetImage(cardData['image']), // Image from assets
                              fit: BoxFit.cover,
                              colorFilter: ColorFilter.mode(
                                Colors.black.withOpacity(0.4), // Dark overlay for text readability
                                BlendMode.darken,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hi, $_userName!', // ব্যবহারকারীর নাম ধরে স্বাগত
                                  style: currentTheme.textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18.sp,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                Text(
                                  cardData['title'], // ছবির মতো টেক্সট
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20.sp,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  cardData['subtitle'],
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      bottom: 1.h,
                      left: 0,
                      right: 0,
                      child: DotsIndicator(
                        dotsCount: _welcomeCards.length,
                        position: _currentPage,
                        decorator: DotsDecorator(
                          color: Colors.white.withOpacity(0.5), // Inactive dot color
                          activeColor: Colors.white, // Active dot color
                          size: Size.square(1.5.w),
                          activeSize: Size(4.w, 1.5.w),
                          activeShape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(0.5.w),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 3.h),

            // Location Update Card (আসল লোকেশন এবং কার্ড সহ)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: currentTheme.cardColor,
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
                    Icon(Icons.location_on, color: currentTheme.primaryColor, size: 6.w),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        'Current Location: $_currentLocation', // এখানে আসল লোকেশন দেখাবে
                        style: currentTheme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _showLocationUpdatePopup, // নতুন পপআপ ফাংশন
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentTheme.primaryColor,
                        foregroundColor: currentTheme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      ),
                      child: Text(
                        'Update',
                        style: currentTheme.textTheme.bodyMedium?.copyWith(
                          color: currentTheme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 3.h),

            // Emergency request button (ছবির মতো)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: SizedBox(
                width: double.infinity,
                height: 7.h,
                child: ElevatedButton(
                  onPressed: _handleEmergencyRequest, // Unified emergency button handler
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentTheme.primaryColor,
                    foregroundColor: currentTheme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: Text(
                    'Emergency Blood Request', // Fixed for recipient
                    style: currentTheme.textTheme.titleMedium?.copyWith(
                      color: currentTheme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 3.h),

            // Main content (now only recipient content)
            _buildRecipientContent(),

            SizedBox(height: 10.h), // Bottom padding for navigation
          ],
        ),
      ),
    );
  }

  // Recipient specific content
  Widget _buildRecipientContent() {
    final currentTheme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: 'people',
                color: currentTheme.colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 2.w),
              Text(
                "Nearby Donors",
                style: currentTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF388E3C), // Green color for available count
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${_nearbyDonors.where((d) => d["isActive"] as bool).length} Available", // Changed to isActive
                  style: currentTheme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _nearbyDonors.length,
          itemBuilder: (context, index) {
            final donor = _nearbyDonors[index];
            return Padding( // Added Padding for consistent spacing with other cards
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: DonorProfileCardWidget( // Using DonorProfileCardWidget as requested
                donor: donor,
                onTap: () => _showDonorProfile(donor), onCall: () {  }, onMessage: () {  }, onCopyPhone: () {  },
              ),
            );
          },
        ),
        SizedBox(height: 2.h),
      ],
    );
  }

  // Header re-added
  Widget _buildHeader() {
    final currentTheme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 2.h, left: 4.w, right: 4.w, bottom: 2.h),
      decoration: BoxDecoration(
        color: currentTheme.primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8.w),
          bottomRight: Radius.circular(8.w),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // App Name on the left
          Text(
            'Roktalap', // Your app name
            style: currentTheme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 22.sp,
            ),
          ),
          // Message and Notification icons on the right
          Row(
            children: [
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'chat_bubble_outline', // Unique message icon
                  color: Colors.white,
                  size: 6.w,
                ),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.messagesScreen);
                },
              ),
              SizedBox(width: 2.w),
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'notifications', // Notification icon
                  color: Colors.white,
                  size: 6.w,
                ),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.notificationPage);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  // New: _handleRefresh from HomeDashboard
  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
    });

    // Show refresh success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Dashboard updated successfully"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showLocationUpdatePopup() {
    final currentTheme = Theme.of(context);
    TextEditingController searchController = TextEditingController();
    List<String> mockLocations = [
      "Farmgait, Dhaka-1215",
      "Mirpur, Dhaka-1216",
      "Gulshan, Dhaka-1212",
      "Dhanmondi, Dhaka",
      "Motijheel, Dhaka",
      "Chittagong, Bangladesh",
      "Sylhet, Bangladesh",
      "Khulna, Bangladesh",
      "Lakshmipur, Bangladesh",
      "Dhaka, Bangladesh",
      "Bangladesh",
    ];
    List<String> filteredSuggestions = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8.w)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 4.w,
                right: 4.w,
                top: 4.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Update Your Location',
                    style: currentTheme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: currentTheme.primaryColor,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  SizedBox(
                    width: double.infinity,
                    height: 7.h,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _determinePosition(); // Call the actual geolocator function
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Location updated from GPS!')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentTheme.primaryColor,
                        foregroundColor: currentTheme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                      ),
                      icon: Icon(Icons.my_location, size: 6.w),
                      label: Text(
                        'Connect to Google Maps',
                        style: currentTheme.textTheme.titleMedium?.copyWith(
                          color: currentTheme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Or search manually:',
                    style: currentTheme.textTheme.bodyLarge,
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search for a location...',
                      prefixIcon: Icon(Icons.search, color: currentTheme.colorScheme.onSurfaceVariant),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: currentTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                    ),
                    style: currentTheme.textTheme.bodyLarge,
                    onChanged: (query) {
                      setModalState(() {
                        filteredSuggestions = mockLocations
                            .where((location) => location.toLowerCase().contains(query.toLowerCase()))
                            .toList();
                      });
                    },
                  ),
                  // Display search suggestions
                  if (filteredSuggestions.isNotEmpty && searchController.text.isNotEmpty)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: 20.h, // Max height for the suggestion list
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filteredSuggestions.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(filteredSuggestions[index]),
                            onTap: () {
                              setModalState(() {
                                searchController.text = filteredSuggestions[index]; // Set text field to selected suggestion
                                filteredSuggestions = []; // Clear suggestions after selection
                              });
                              Navigator.pop(context); // Close modal
                              setState(() { // Update dashboard state
                                _currentLocation = searchController.text; // Use the selected suggestion
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Location updated to: ${searchController.text}')),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  SizedBox(height: 4.h),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // New: _handleEmergencyRequest from HomeDashboard, adapted for both user types
  void _handleEmergencyRequest() {
    String? _selectedBloodGroupForRequest;
    TextEditingController _phoneNumberController = TextEditingController();
    final currentTheme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                'Emergency Blood Request', // Fixed for recipient
                style: TextStyle(color: currentTheme.primaryColor),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Submit an emergency blood request to notify nearby donors?'), // Fixed for recipient
                  SizedBox(height: 2.h),
                  TextField(
                    controller: _phoneNumberController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Your Phone Number',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone, color: currentTheme.colorScheme.onSurfaceVariant),
                      labelStyle: currentTheme.textTheme.bodyLarge?.copyWith(
                        color: currentTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    style: currentTheme.textTheme.bodyLarge,
                  ),
                  SizedBox(height: 2.h),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Blood Type Required',
                      border: OutlineInputBorder(),
                      labelStyle: currentTheme.textTheme.bodyLarge?.copyWith(
                        color: currentTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: _selectedBloodGroupForRequest,
                    items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                        .map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(type, style: currentTheme.textTheme.bodyLarge),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBloodGroupForRequest = value;
                      });
                    },
                    dropdownColor: currentTheme.colorScheme.surface,
                    style: currentTheme.textTheme.bodyLarge,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel', style: currentTheme.textTheme.labelLarge),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_phoneNumberController.text.isEmpty || _selectedBloodGroupForRequest == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please enter phone number and select blood group.')),
                      );
                      return;
                    }
                    Navigator.pop(context);
                    _submitEmergencyRequest(
                      _phoneNumberController.text,
                      _selectedBloodGroupForRequest!,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentTheme.primaryColor,
                    foregroundColor: currentTheme.colorScheme.onPrimary,
                  ),
                  child: Text('Submit Request'), // Fixed for recipient
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _submitEmergencyRequest(String phoneNumber, String bloodGroup) {
    final currentTheme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Emergency request for $bloodGroup from $phoneNumber submitted successfully!'), // Fixed for recipient
        backgroundColor: currentTheme.colorScheme.tertiary,
      ),
    );
    // Add your actual logic here (e.g., API call to send request to server)
  }

  // New: _handleContactDonor from HomeDashboard (renamed to _callDonor for clarity)
  void _callDonor(Map<String, dynamic> donor) async {
    final phoneNumber = donor['phone'];
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      final Uri launchUri = Uri(
        scheme: 'tel',
        path: phoneNumber,
      );
      try {
        if (await canLaunchUrl(launchUri)) {
          await launchUrl(launchUri);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not launch dialer for $phoneNumber')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error launching dialer: ${e.toString()}')),
          );
        }
        print('Error launching dialer: $e');
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Phone number not available')),
        );
      }
    }
  }

  // New: _handleChatWithDonor from HomeDashboard (renamed to _messageDonor for clarity)
  void _messageDonor(Map<String, dynamic> donor) {
    Navigator.pushNamed(
      context,
      AppRoutes.individualChatScreen,
      arguments: {
        'conversation_id': 'mock_conversation_${donor['id']}',
        'contact_name': donor['name'],
        'contact_blood_type': donor['bloodType'],
        'contact_avatar': donor['avatar'],
        'is_online': donor['isActive'],
        'user_type': _userType, // Pass the current user type
      },
    );
  }

  // ডোনার প্রোফাইল দেখানোর ফাংশন (Existing in RecipientDashboard)
  void _showDonorProfile(Map<String, dynamic> donor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the modal to take up more height
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DonorProfileModalWidget(
          donor: donor,
          onCopyPhone: () => _copyPhoneNumber(donor['phone']), // Pass phone number to copy
          onMessage: () => _messageDonor(donor), // Pass donor to message
          onReviewSubmitted: (rating, comment) => _submitReview(donor, rating, comment), onCall: () {  },
        );
      },
    );
  }

  // Helper function to copy phone number (Existing in RecipientDashboard)
  void _copyPhoneNumber(String? phoneNumber) async {
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      try {
        await Clipboard.setData(ClipboardData(text: phoneNumber));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Phone number copied to clipboard!')),

          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to copy phone number: ${e.toString()}')),
          );
        }
        print('Error copying to clipboard: $e'); // For debugging
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Phone number not available')),
        );
      }
    }
  }

  // Helper function to submit review (Existing in RecipientDashboard)
  void _submitReview(Map<String, dynamic> donor, double rating, String comment) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Review for ${donor['name']} submitted: $rating stars, "$comment"'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    setState(() {
      bool updated = false;
      for (var list in [_activeDonors, _nearbyDonors]) {
        final donorIndex = list.indexWhere((d) => d['id'] == donor['id']);
        if (donorIndex != -1) {
          if (!list[donorIndex].containsKey('reviews')) {
            list[donorIndex]['reviews'] = [];
          }
          list[donorIndex]['reviews'].add({'rating': rating, 'comment': comment});
          final totalRating = list[donorIndex]['reviews'].fold(0.0, (sum, review) => sum + (review['rating'] as num));
          list[donorIndex]['rating'] = totalRating / list[donorIndex]['reviews'].length;
          updated = true;
          break;
        }
      }
    });
  }

  void _showNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('No new notifications'),
      ),
    );
  }

  void _handleSettingsTap(String title) {
    switch (title) {
      case 'Account Settings':
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Navigating to Account Settings')));
        break;
      case 'Notification Preferences':
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Navigating to Notification Preferences')));
        break;
      case 'Language':
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Navigating to Language Settings')));
        break;
      case 'Help & Support':
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Navigating to Help & Support')));
        break;
      case 'About App':
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Navigating to About App')));
        break;
    }
  }

  void _logout() {
    final currentTheme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: currentTheme.textTheme.labelLarge),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login-screen',
                    (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: currentTheme.colorScheme.error,
            ),
            child: Text('Logout', style: currentTheme.textTheme.labelLarge?.copyWith(color: currentTheme.colorScheme.onError)),
          ),
        ],
      ),
    );
  }
}
