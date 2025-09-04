import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Clipboard এর জন্য
import 'package:roktalap/presentation/donor_dashboard/widgets/curved_bottom_navigation.dart'; // সঠিক CurvedBottomNavigation ইম্পোর্ট
import 'package:sizer/sizer.dart';
import 'package:geolocator/geolocator.dart'; // geolocator re-added for real location
import 'package:dots_indicator/dots_indicator.dart'; // Add dots_indicator for carousel
import 'dart:async'; // Timer এর জন্য
import 'package:timeago/timeago.dart' as timeago; // For timeago.format
import 'package:url_launcher/url_launcher.dart'; // For making phone calls
import 'package:image_picker/image_picker.dart'; // For image picking
import 'package:shared_preferences/shared_preferences.dart'; // For storing certificate upload date
import 'package:intl/intl.dart'; // For date formatting
import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import '../../widgets/custom_image_widget.dart'; // CustomImageWidget এর জন্য
import '../donor_messages_screen/donor_messages_screen.dart';
import '../donor_profile_page/donor_profile_page.dart'; // DonorProfilePage ইম্পোর্ট করা হয়েছে
import '../donor_settings_page/donor_settings_page.dart'; // DonorSettingsPage ইম্পোর্ট করা হয়েছে
import '../donor_notification_page/donor_notification_page.dart'; // DonorNotificationPage ইম্পোর্ট করা হয়েছে
import '../../routes/app_routes.dart'; // AppRoutes ইম্পোর্ট করা হয়েছে
import '../donors_map_page/donors_map_page.dart';
// import '../recipient_dashboard/widgets/curved_bottom_navigation.dart'; // এই লাইনটি অপ্রয়োজনীয়, তাই মুছে ফেলা হয়েছে
import '../../providers/theme_provider.dart'; // ThemeProvider ইম্পোর্ট করা হয়েছে
import '../../providers/language_provider.dart'; // LanguageProvider ইম্পোর্ট করা হয়েছে

class DonorDashboard extends StatefulWidget {
  const DonorDashboard({Key? key}) : super(key: key);

  @override
  State<DonorDashboard> createState() => _DonorDashboardState();
}

class _DonorDashboardState extends State<DonorDashboard>
    with TickerProviderStateMixin {
  int _currentTabIndex = 0;
  late TabController _tabController;
  PageController _pageController = PageController(); // Carousel এর জন্য PageController
  int _currentPage = 0; // Carousel এর বর্তমান পেজ
  Timer? _timer; // Auto-slide এর জন্য Timer

  // Combined User Data (from HomeDashboard and DonorDashboard)
  String _userName = "Tahsin Ibne Ismail"; // ব্যবহারকারীর নাম
  String _userBloodGroup = "B+"; // ব্যবহারকারীর ব্লাড গ্রুপ
  String _userPhone = "0123456789"; // ব্যবহারকারীর ফোন নম্বর
  String _userEmail = "abc@gmail.com"; // ব্যবহারকারীর ইমেইল
  String _userZila = "Lakshmipur";
  String _userUpazila = "Lakshmipur";
  String _userDivision = "Chattogram";
  String _userCountry = "Bangladesh";
  String _userAbout = "I am a dedicated blood donor ready to help those in need."; // ব্যবহারকারীর অ্যাবাউট সেকশন
  String _userType = 'donor'; // Mock user type - fixed to 'donor'

  // Donation statistics
  int _totalDonations = 0; // Total donations made
  String _lastDonationDate = "Never"; // Last donation date
  DateTime? _lastCertificateUploadDate; // Last certificate upload date
  bool _isRefreshing = false; // For RefreshIndicator

  // Updated mock data for emergency blood requests (from recipients)
  final List<Map<String, dynamic>> _emergencyRequests = [
    {
      "id": '1',
      "patientName": "Tarek Monowar",
      "bloodType": "A+",
      "location": "Farmgait, Dhaka-1215",
      "avatar": "assets/images/patient_profile_1.png",
      "phone": "+8801712345678",
      "urgency": "High",
      "requestTime": DateTime.now().subtract(Duration(hours: 2)),
      "hospital": "Dhaka Medical College",
      "isActive": true,
    },
    {
      "id": '2',
      "patientName": "Fahim Ahmed",
      "bloodType": "B-",
      "location": "Mirpur, Dhaka-1216",
      "avatar": "assets/images/patient_profile_2.png",
      "phone": "+8801987654321",
      "urgency": "Medium",
      "requestTime": DateTime.now().subtract(Duration(hours: 5)),
      "hospital": "Bangabandhu Sheikh Mujib Medical University",
      "isActive": true,
    },
    {
      "id": '3',
      "patientName": "Nusrat Jahan",
      "bloodType": "O+",
      "location": "Gulshan, Dhaka-1212",
      "avatar": "assets/images/patient_profile_3.png",
      "phone": "+8801555666777",
      "urgency": "Critical",
      "requestTime": DateTime.now().subtract(Duration(minutes: 30)),
      "hospital": "United Hospital",
      "isActive": false,
    }
  ];

  String _currentLocation = "Fetching location..."; // Initial state for location
  String _googleMapsApiKey = "AIzaSyCDsm3RSogOBs3DIonQ38BfRPSe4ChMA10"; // আপনার দেওয়া API Key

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
    _tabController = TabController(length: 4, vsync: this); // 4টি ট্যাব: Home, Map, Profile, Settings
    _determinePosition(); // Fetch real location on init
    _loadDonationData(); // Load donation data from shared preferences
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

  // Load donation data from shared preferences
  Future<void> _loadDonationData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _totalDonations = prefs.getInt('total_donations') ?? 0;
      _lastDonationDate = prefs.getString('last_donation_date') ?? "Never";
      final timestamp = prefs.getString('last_certificate_upload_date');
      if (timestamp != null) {
        _lastCertificateUploadDate = DateTime.parse(timestamp);
      }
    });
  }

  // Save donation data to shared preferences
  Future<void> _saveDonationData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_donations', _totalDonations);
    await prefs.setString('last_donation_date', _lastDonationDate);
    if (_lastCertificateUploadDate != null) {
      await prefs.setString('last_certificate_upload_date', _lastCertificateUploadDate!.toIso8601String());
    }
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
            const DonorsMapPage(), // Using DonorsMapPage
            const DonorProfilePage(), // DonorProfilePage
            // === এই অংশটি পরিবর্তন/যোগ করা হয়েছে ===
            const DonorSettingsPage(), // DonorSettingsPage যুক্ত করা হয়েছে
            // === পরিবর্তিত অংশ শেষ ===
          ],
        ),
      ),
      // === এই অংশটি পরিবর্তন করা হয়েছে ===
      bottomNavigationBar: CurvedBottomNavigation(
        currentIndex: _currentTabIndex,
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
          });
          _tabController.animateTo(index);
        },
        // কাস্টম উইজেটের জন্য items প্যারামিটারটি এখানে দেওয়া হয়েছে
        items: const [
          Icon(Icons.home, size: 30, color: Colors.white),
          Icon(Icons.map, size: 30, color: Colors.white),
          Icon(Icons.person, size: 30, color: Colors.white),
          Icon(Icons.settings, size: 30, color: Colors.white),
        ],
      ),
      // === পরিবর্তিত অংশ শেষ ===
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _handleEmergencyAlert,
        backgroundColor: currentTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: Icon(Icons.notifications_active, size: 6.w),
        label: Text(
          'Emergency Alert',
          style: currentTheme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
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
            _buildHeader(), // Header Section
            SizedBox(height: 2.h), // Add some initial spacing
            // Welcome Card with Carousel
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
            // Location Update Card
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
                      onPressed: _showLocationUpdatePopup,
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
            // Donation Statistics
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                children: [
                  Expanded(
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
                      child: Column(
                        children: [
                          Text(
                            _totalDonations.toString(),
                            style: currentTheme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: currentTheme.primaryColor,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'Total Donations',
                            style: currentTheme.textTheme.bodyMedium?.copyWith(
                              color: currentTheme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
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
                      child: Column(
                        children: [
                          Text(
                            _lastDonationDate,
                            style: currentTheme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: currentTheme.primaryColor,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'Last Donation',
                            style: currentTheme.textTheme.bodyMedium?.copyWith(
                              color: currentTheme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 3.h),
            // Upload Certificate Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: SizedBox(
                width: double.infinity,
                height: 7.h,
                child: ElevatedButton.icon(
                  onPressed: _handleUploadCertificate,
                  icon: Icon(Icons.upload_file, size: 6.w),
                  label: Text(
                    'Upload Donation Certificate',
                    style: currentTheme.textTheme.titleMedium?.copyWith(
                      color: currentTheme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentTheme.primaryColor,
                    foregroundColor: currentTheme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                ),
              ),
            ),
            SizedBox(height: 3.h),
            // === এই অংশটি পুরোপুরি পরিবর্তন করুন ===
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _emergencyRequests.length,
              itemBuilder: (context, index) {
                final request = _emergencyRequests[index];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: Container(
                    // কন্টেইনারের প্যাডিং এবং ডেকোরেশন
                    padding: EdgeInsets.all(3.w), // প্যাডিং কমানো হয়েছে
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
                      border: Border.all(color: currentTheme.primaryColor.withOpacity(0.1)), // হালকা বর্ডার যোগ
                    ),
                    child: Row(
                      children: [
                        // প্রোফাইল ছবি
                        CircleAvatar(
                          radius: 8.w, // আগের 15.w/2 = 7.5w, এখন 8w করা হলো
                          backgroundColor: Colors.grey[200],
                          backgroundImage: request['avatar'] != null
                              ? AssetImage(request['avatar'])
                              : null,
                          child: request['avatar'] == null
                              ? Icon(Icons.person, size: 8.w, color: Colors.grey)
                              : null,
                        ),
                        SizedBox(width: 4.w),
                        // মাঝখানের তথ্য (নাম, ব্লাড গ্রুপ, লোকেশন, সময়)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // নাম এবং রেটিং/স্কোর একসাথে
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // নাম
                                  Expanded(
                                    child: Text(
                                      request['patientName'],
                                      style: currentTheme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold, // নাম বোল্ড করা হলো
                                        fontSize: 16.sp,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // রেটিং/স্কোর (ছবি অনুযায়ী)

                                ],
                              ),
                              SizedBox(height: 0.8.h),
                              // ব্লাড গ্রুপ এবং সময় একসাথে
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // ব্লাড গ্রুপ
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.3.h),
                                    decoration: BoxDecoration(
                                      color: currentTheme.primaryColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      request['bloodType'],
                                      style: currentTheme.textTheme.bodyMedium?.copyWith(
                                        color: currentTheme.primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  // সময় (timeago ব্যবহার করে)
                                  Text(
                                    timeago.format(request['requestTime'], locale: 'en_short'),
                                    style: currentTheme.textTheme.bodySmall?.copyWith(
                                      color: currentTheme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 0.8.h),
                              // লোকেশন এবং দূরত্ব একসাথে
                              Row(
                                children: [
                                  Icon(Icons.location_on, size: 4.w, color: currentTheme.colorScheme.onSurfaceVariant),
                                  SizedBox(width: 1.w),
                                  Expanded(
                                    child: Text(
                                      request['location'],
                                      style: currentTheme.textTheme.bodySmall?.copyWith(
                                        color: currentTheme.colorScheme.onSurfaceVariant,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // দূরত্ব (মক ডেটা)
                                  Text(
                                    '(3.2 km)',
                                    style: currentTheme.textTheme.bodySmall?.copyWith(
                                      color: currentTheme.primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 2.w), // আইকনগুলোর আগে একটু স্পেস
                        // কল এবং মেসেজ আইকন
                        Column(
                          mainAxisSize: MainAxisSize.min, // কলামটি শুধু প্রয়োজনীয় জায়গা নেবে
                          children: [
                            // Call Button
                            InkWell(
                              onTap: () => _callRecipient(request['phone']),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.call,
                                  color: Colors.red,
                                  size: 5.w,
                                ),
                              ),
                            ),
                            SizedBox(height: 1.h),
                            // Message Button
                            InkWell(
                              onTap: () => _messageRecipient(request),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.message,
                                  color: Colors.red,
                                  size: 5.w,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 15.h), // Bottom padding for navigation and FAB
          ],
        ),
      ),
    );
  }

  // Header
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DonorMessagesScreen(),
                    ),
                  );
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DonorNotificationPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Handle refresh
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

  // Show location update popup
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
                        'Use Current Location',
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

  // Handle emergency alert
  void _handleEmergencyAlert() {
    final currentTheme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Emergency Alert',
            style: TextStyle(color: currentTheme.primaryColor),
          ),
          content: Text('Send emergency alert to nearby recipients that you are available for immediate blood donation?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: currentTheme.textTheme.labelLarge),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _submitEmergencyAlert();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: currentTheme.primaryColor,
                foregroundColor: currentTheme.colorScheme.onPrimary,
              ),
              child: Text('Send Alert'),
            ),
          ],
        );
      },
    );
  }

  // Submit emergency alert
  void _submitEmergencyAlert() {
    final currentTheme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Emergency alert sent to nearby recipients!'),
        backgroundColor: currentTheme.colorScheme.tertiary,
      ),
    );
    // Add your actual logic here (e.g., API call to send alert to server)
  }

  // Handle upload certificate
  Future<void> _handleUploadCertificate() async {
    // Check if user can upload certificate (cooldown period)
    if (_lastCertificateUploadDate != null) {
      final nextUploadDate = _lastCertificateUploadDate!.add(const Duration(days: 90)); // 90 days cooldown
      if (DateTime.now().isBefore(nextUploadDate)) {
        final remainingDays = nextUploadDate.difference(DateTime.now()).inDays;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You can upload a certificate again in $remainingDays days.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      // Simulate upload process
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Uploading certificate...'),
            ],
          ),
        ),
      );

      // Simulate network delay
      await Future.delayed(Duration(seconds: 2));

      // Close dialog
      Navigator.pop(context);

      // Update donation data
      setState(() {
        _totalDonations++;
        _lastDonationDate = DateFormat('MMM dd, yyyy').format(DateTime.now());
        _lastCertificateUploadDate = DateTime.now();
      });

      // Save to shared preferences
      await _saveDonationData();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Certificate uploaded successfully! Your donation has been recorded.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // Call recipient
  void _callRecipient(String? phoneNumber) async {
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

  // Message recipient
  void _messageRecipient(Map<String, dynamic> recipient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DonorMessagesScreen(),
      ),
    );
  }
}