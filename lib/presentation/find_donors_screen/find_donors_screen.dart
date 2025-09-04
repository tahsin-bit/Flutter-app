import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago; // For timeago.format
import 'package:flutter/services.dart'; // For Clipboard
import 'package:url_launcher/url_launcher.dart'; // For making phone calls

import '../../core/app_export.dart'; // AppTheme এবং AppRoutes এর জন্য
import './widgets/donor_profile_card_widget.dart';
import './widgets/donor_profile_modal_widget.dart';
import './widgets/empty_donors_widget.dart';
import '../messages_screen/messages_screen.dart'; // individual_chat_screen এর জন্য সঠিক ইম্পোর্ট পাথ
import '../../routes/app_routes.dart'; // AppRoutes ইম্পোর্ট করা হয়েছে

class FindDonorsScreen extends StatefulWidget {
  const FindDonorsScreen({super.key});

  @override
  State<FindDonorsScreen> createState() => _FindDonorsScreenState();
}

class _FindDonorsScreenState extends State<FindDonorsScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedBloodGroup = 'All';
  String _selectedAvailability = 'All';
  String _selectedDistance = '50km';
  String _sortBy = 'Nearest';
  bool _isLoading = false;
  List<Map<String, dynamic>> _filteredDonors = [];

  String? _selectedDivision; // নতুন: বিভাগের জন্য
  String? _selectedZila; // নতুন: জেলার জন্য
  String? _selectedUpazila; // নতুন: উপজেলার জন্য

  // Mock donors data that would come from Supabase
  final List<Map<String, dynamic>> _allDonors = [
    {
      'id': '1',
      'name': 'Tarek Monowar',
      'bloodType': 'A+',
      'location': 'Farmgait, Dhaka-1215', // Updated location for consistency
      'distance': 2.3,
      'rating': 4.9,
      'totalDonations': 1, // Changed to 1 as per image
      'lastDonation': DateTime(2025, 5, 25), // Changed date as per image
      'isActive': true,
      'isVerified': true,
      'phone': '+8801712345678',
      'avatar':
      'assets/images/donor_profile_1.png', // Local asset path
      'about':
      'Experienced donor committed to saving lives through regular blood donation.',
      'reviews': [
        {'rating': 5, 'comment': 'Very reliable and helpful donor'},
        {'rating': 5, 'comment': 'Responded quickly during emergency'}
      ],
      'lastActive': DateTime.now().subtract(Duration(minutes: 15)),
      'zila': 'Dhaka',
      'upazila': 'Dhanmondi',
      'division': 'Dhaka Division',
      'country': 'Bangladesh',
    },
    {
      'id': '2',
      'name': 'Fahim Ahmed',
      'bloodType': 'B+',
      'location': 'Mirpur, Dhaka-1216', // Updated location for consistency
      'distance': 3.7,
      'rating': 4.8,
      'totalDonations': 3, // Changed to 3 as per image
      'lastDonation': DateTime(2025, 6, 10), // Changed date as per image
      'isActive': true,
      'isVerified': true, // Changed to true for testing verified display
      'phone': '+8801987654321',
      'avatar':
      'assets/images/donor_profile_2.png', // Local asset path
      'about': 'Regular donor passionate about helping others in need.',
      'reviews': [
        {'rating': 5, 'comment': 'Amazing person, very caring'},
        {'rating': 4, 'comment': 'Great communication'}
      ],
      'lastActive': DateTime.now().subtract(Duration(hours: 2)),
      'zila': 'Dhaka',
      'upazila': 'Mirpur',
      'division': 'Dhaka Division',
      'country': 'Bangladesh',
    },
    {
      'id': '3',
      'name': 'Nusrat Jahan', // Changed name as per image
      'bloodType': 'O+', // Changed blood type as per image
      'location': 'Gulshan, Dhaka-1212', // Changed location as per image
      'distance': 5.2,
      'rating': 4.7,
      'totalDonations': 2, // Changed to 2 as per image
      'lastDonation': DateTime(2025, 7, 01), // Changed date as per image
      'isActive': false,
      'isVerified': true,
      'phone': '+8801555666777',
      'avatar':
      'assets/images/donor_profile_3.png', // Local asset path
      'about':
      'Long-time donor with extensive experience in emergency situations.',
      'reviews': [
        {'rating': 5, 'comment': 'Very experienced and professional'},
        {'rating': 4, 'comment': 'Helped during critical time'}
      ],
      'lastActive': DateTime.now().subtract(Duration(days: 3)),
      'zila': 'Dhaka',
      'upazila': 'Dhanmondi',
      'division': 'Dhaka Division',
      'country': 'Bangladesh',
    },
    {
      'id': '4',
      'name': 'Rashida Begum',
      'bloodType': 'AB-',
      'location': 'Uttara, Dhaka',
      'distance': 8.1,
      'rating': 4.9,
      'totalDonations': 12,
      'lastDonation': DateTime.now().subtract(Duration(days: 20)),
      'isActive': true,
      'isVerified': false,
      'phone': '+8801444555666',
      'avatar':
      'assets/images/donor_profile_4.png', // Local asset path
      'about': 'New to regular donation but very committed to the cause.',
      'reviews': [
        {'rating': 5, 'comment': 'Very responsive and kind'},
      ],
      'lastActive': DateTime.now().subtract(Duration(minutes: 30)),
      'zila': 'Dhaka',
      'upazila': 'Uttara',
      'division': 'Dhaka Division',
      'country': 'Bangladesh',
    },
    {
      'id': '5',
      'name': 'Karim Ahmed',
      'bloodType': 'O-',
      'location': 'Wari, Dhaka',
      'distance': 6.8,
      'rating': 4.6,
      'totalDonations': 28,
      'lastDonation': DateTime.now().subtract(Duration(days: 40)),
      'isActive': true,
      'isVerified': true,
      'phone': '+8801333444555',
      'avatar':
      'assets/images/donor_profile_5.png', // Local asset path
      'about': 'Universal donor dedicated to helping emergency cases.',
      'reviews': [
        {'rating': 5, 'comment': 'Universal donor, always available'},
        {'rating': 4, 'comment': 'Very reliable'}
      ],
      'lastActive': DateTime.now().subtract(Duration(hours: 1)),
      'zila': 'Dhaka',
      'upazila': 'Wari',
      'division': 'Dhaka Division',
      'country': 'Bangladesh',
    },
  ];

  final List<String> _bloodGroups = [
    'All', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  final List<String> _availabilityOptions = [
    'All',
    'Active Now',
    'Available Today',
    'Recently Active'
  ];
  final List<String> _distanceOptions = ['5km', '10km', '20km', '50km'];
  final List<String> _sortOptions = [
    'Nearest',
    'Highest Rated',
    'Most Active',
    'Most Donations'
  ];

  // Comprehensive mock location data for Bangladesh (copied from RecipientMapPage)
  final Map<String, Map<String, List<String>>> _bangladeshLocations = {
    'Dhaka Division': {
      'Dhaka': ['Dhanmondi', 'Mirpur', 'Gulshan', 'Shahbag', 'Motijheel'],
      'Gazipur': ['Gazipur Sadar', 'Kaliakair', 'Kapasia'],
      'Narayanganj': ['Narayanganj Sadar', 'Fatullah', 'Rupganj'],
      'Faridpur': ['Faridpur Sadar', 'Bhanga', 'Boalmari'],
      'Gopalganj': ['Gopalganj Sadar', 'Kashiani', 'Muksudpur'],
      'Kishoreganj': ['Kishoreganj Sadar', 'Bhairab', 'Pakundia'],
      'Madaripur': ['Madaripur Sadar', 'Shibchar', 'Rajoir'],
      'Manikganj': ['Manikganj Sadar', 'Singair', 'Daulatpur'],
      'Munshiganj': ['Munshiganj Sadar', 'Louhajang', 'Sreenagar'],
      'Narsingdi': ['Narsingdi Sadar', 'Palash', 'Raipura'],
      'Rajbari': ['Rajbari Sadar', 'Baliakandi', 'Goalandaghat'],
      'Shariatpur': ['Shariatpur Sadar', 'Naria', 'Damudya'],
      'Tangail': ['Tangail Sadar', 'Basail', 'Delduar'],
    },
    'Chattogram Division': {
      'Chattogram': ['Chattogram Sadar', 'Anwara', 'Boalkhali'],
      'Cox\'s Bazar': ['Cox\'s Bazar Sadar', 'Ukhiya', 'Teknaf'],
      'Lakshmipur': ['Lakshmipur Sadar', 'Ramganj', 'Raipur', 'Kamalnagar', 'Komolnagar'],
      'Bandarban': ['Bandarban Sadar', 'Thanchi', 'Ruma'],
      'Brahmanbaria': ['Brahmanbaria Sadar', 'Akhaura', 'Kasba'],
      'Chandpur': ['Chandpur Sadar', 'Hajiganj', 'Kachua'],
      'Comilla': ['Comilla Sadar', 'Barura', 'Brahmanpara'],
      'Feni': ['Feni Sadar', 'Chhagalnaiya', 'Daganbhuiyan'],
      'Khagrachhari': ['Khagrachhari Sadar', 'Ramgarh', 'Dighinala'],
      'Noakhali': ['Noakhali Sadar', 'Begumganj', 'Chatkhil'],
      'Rangamati': ['Rangamati Sadar', 'Kaptai', 'Bagaichhari'],
    },
    'Khulna Division': {
      'Khulna': ['Khulna Sadar', 'Dacope', 'Dumuria'],
      'Jessore': ['Jessore Sadar', 'Bagherpara', 'Chaugachha'],
      'Bagerhat': ['Bagerhat Sadar', 'Fakirhat', 'Mollahat'],
      'Chuadanga': ['Chuadanga Sadar', 'Damurhuda', 'Jibannagar'],
      'Kushtia': ['Kushtia Sadar', 'Bheramara', 'Daulatpur'],
      'Magura': ['Magura Sadar', 'Mohammadpur', 'Shalikha'],
      'Meherpur': ['Meherpur Sadar', 'Gangni', 'Mujibnagar'],
      'Narail': ['Narail Sadar', 'Kalia', 'Lohagara'],
      'Satkhira': ['Satkhira Sadar', 'Assasuni', 'Debhata'],
    },
    'Barishal Division': {
      'Barishal': ['Barishal Sadar', 'Bakerganj', 'Babuganj'],
      'Bhola': ['Bhola Sadar', 'Borhanuddin', 'Char Fasson'],
      'Jhalokati': ['Jhalokati Sadar', 'Nalchity', 'Rajapur'],
      'Patuakhali': ['Patuakhali Sadar', 'Bauphal', 'Dashmina'],
      'Pirojpur': ['Pirojpur Sadar', 'Bhandaria', 'Kawkhali'],
      'Barguna': ['Barguna Sadar', 'Amtali', 'Betagi'],
    },
    'Mymensingh Division': {
      'Mymensingh': ['Mymensingh Sadar', 'Bhaluka', 'Gaffargaon'],
      'Jamalpur': ['Jamalpur Sadar', 'Dewanganj', 'Islampur'],
      'Netrokona': ['Netrokona Sadar', 'Barhatta', 'Durgapur'],
      'Sherpur': ['Sherpur Sadar', 'Nalitabari', 'Nakla'],
    },
    'Rajshahi Division': {
      'Rajshahi': ['Rajshahi Sadar', 'Bagha', 'Bagmara'],
      'Bogra': ['Bogra Sadar', 'Adamdighi', 'Dhunat'],
      'Joypurhat': ['Joypurhat Sadar', 'Akkelpur', 'Kalai'],
      'Naogaon': ['Naogaon Sadar', 'Atrai', 'Badalgachhi'],
      'Natore': ['Natore Sadar', 'Baraigram', 'Bagatipara'],
      'Pabna': ['Pabna Sadar', 'Atghoria', 'Bera'],
      'Sirajganj': ['Sirajganj Sadar', 'Belkuchi', 'Chauhali'],
      'Chapainawabganj': ['Chapainawabganj Sadar', 'Bholahat', 'Gomostapur'],
    },
    'Rangpur Division': {
      'Rangpur': ['Rangpur Sadar', 'Badarganj', 'Gangachhara'],
      'Dinajpur': ['Dinajpur Sadar', 'Birampur', 'Biral'],
      'Gaibandha': ['Gaibandha Sadar', 'Fulchhari', 'Gobindaganj'],
      'Kurigram': ['Kurigram Sadar', 'Bhurungamari', 'Char Rajibpur'],
      'Lalmonirhat': ['Lalmonirhat Sadar', 'Aditmari', 'Hatibandha'],
      'Nilphamari': ['Nilphamari Sadar', 'Dimla', 'Domar'],
      'Panchagarh': ['Panchagarh Sadar', 'Atwari', 'Boda'],
      'Thakurgaon': ['Thakurgaon Sadar', 'Baliadangi', 'Pirganj'],
    },
    'Sylhet Division': {
      'Sylhet': ['Sylhet Sadar', 'Balaganj', 'Beanibazar'],
      'Habiganj': ['Habiganj Sadar', 'Ajmiriganj', 'Bahubal'],
      'Moulvibazar': ['Moulvibazar Sadar', 'Barlekha', 'Juri'],
      'Sunamganj': ['Sunamganj Sadar', 'Bishwamvarpur', 'Chhatak'],
    },
  };

  get parentParentDivision => null;

  @override
  void initState() {
    super.initState();
    _filteredDonors = List.from(_allDonors);
    _searchController.addListener(_onSearchChanged); // Add listener for search bar
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged); // Remove listener
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar with Filter Icon
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search donors name and loca.......',
                          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                          ),
                          prefixIcon: Icon(Icons.search, color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                            icon: Icon(Icons.clear, color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged(); // Manually trigger search update
                            },
                          )
                              : null,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 3.w),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                    ),
                    child: IconButton(
                      onPressed: () => _showFilterModal(context),
                      icon: CustomIconWidget(
                        iconName: 'tune',
                        color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                        size: 6.w,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Blood Group Filter Chips
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _bloodGroups.map((group) {
                    final isSelected = _selectedBloodGroup == group;
                    return Padding(
                      padding: EdgeInsets.only(right: 2.w),
                      child: ChoiceChip(
                        label: Text(group),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryLight,
                        labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isSelected ? Colors.white : (isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight),
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _selectedBloodGroup = group;
                          });
                          _applyFilters();
                        },
                        backgroundColor: isDark ? AppTheme.cardDark : AppTheme.cardLight,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primaryLight : (isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight.withOpacity(0.5)),
                            width: 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            SizedBox(height: 2.h),

            // Results Count and Sort
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_filteredDonors.length} donors found',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showSortModal(context),
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'sort',
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          'Sort: $_sortBy',
                          style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Donors List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredDonors.isEmpty
                  ? const EmptyDonorsWidget()
                  : RefreshIndicator(
                onRefresh: _refreshDonors,
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: _filteredDonors.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 2.h),
                      child: DonorProfileCardWidget(
                        donor: _filteredDonors[index],
                        onTap: () => _showDonorProfile(_filteredDonors[index]),
                        onCopyPhone: () => _copyPhoneNumber(_filteredDonors[index]['phone']),
                        onMessage: () => _messageDonor(_filteredDonors[index]), onCall: () {  },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _applyFilters() {
    setState(() {
      _filteredDonors = _allDonors.where((donor) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          final query = _searchQuery.toLowerCase();
          final name = donor['name'].toString().toLowerCase();
          final location = donor['location'].toString().toLowerCase();
          if (!name.contains(query) && !location.contains(query)) {
            return false;
          }
        }

        // Blood group filter
        if (_selectedBloodGroup != 'All' &&
            donor['bloodType'] != _selectedBloodGroup) {
          return false;
        }

        // Location filter (Updated to use Division, Zila, Upazila)
        if (_selectedDivision != null && donor['division'] != _selectedDivision) {
          return false;
        }
        if (_selectedZila != null && donor['zila'] != _selectedZila) {
          return false;
        }
        if (_selectedUpazila != null && donor['upazila'] != _selectedUpazila) {
          return false;
        }

        // Availability filter
        if (_selectedAvailability != 'All') {
          switch (_selectedAvailability) {
            case 'Active Now':
              if (!donor['isActive']) return false;
              break;
            case 'Available Today':
              final lastActive = donor['lastActive'] as DateTime;
              if (DateTime.now().difference(lastActive).inHours > 24)
                return false;
              break;
            case 'Recently Active':
              final lastActive = donor['lastActive'] as DateTime;
              if (DateTime.now().difference(lastActive).inDays > 7)
                return false;
              break;
          }
        }

        // Distance filter
        final maxDistance =
        double.parse(_selectedDistance.replaceAll('km', ''));
        if (donor['distance'] > maxDistance) {
          return false;
        }

        return true;
      }).toList();

      // Apply sorting
      _filteredDonors.sort((a, b) {
        switch (_sortBy) {
          case 'Nearest':
            return a['distance'].compareTo(b['distance']);
          case 'Highest Rated':
            return b['rating'].compareTo(a['rating']);
          case 'Most Active':
            final aLastActive = a['lastActive'] as DateTime;
            final bLastActive = b['lastActive'] as DateTime;
            return bLastActive.compareTo(aLastActive);
          case 'Most Donations':
            return b['totalDonations'].compareTo(a['totalDonations']);
          default:
            return 0;
        }
      });
    });
  }

  Future<void> _refreshDonors() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // In real app, this would fetch from Supabase
    // final donors = await SupabaseService.client.from('donors').select();

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donors list refreshed'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showFilterModal(BuildContext context) {
    final currentTheme = Theme.of(context);
    String? tempSelectedDivision = _selectedDivision;
    String? tempSelectedZila = _selectedZila;
    String? tempSelectedUpazila = _selectedUpazila;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 60.h,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Text(
              'Filter Donors',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 3.h),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location Filters (Division, Zila, Upazila)
                    Text(
                      'Location',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    _buildFilterDropdown('Division', _bangladeshLocations.keys.toList(), tempSelectedDivision, (newValue) {
                      setState(() {
                        tempSelectedDivision = newValue;
                        tempSelectedZila = null; // Reset Zila when Division changes
                        tempSelectedUpazila = null; // Reset Upazila when Division changes
                      });
                    }),
                    SizedBox(height: 2.h),
                    _buildFilterDropdown('Zila', _getZilasForDivision(tempSelectedDivision), tempSelectedZila, (newValue) {
                      setState(() {
                        tempSelectedZila = newValue;
                        tempSelectedUpazila = null; // Reset Upazila when Zila changes
                      });
                    }),
                    SizedBox(height: 2.h),
                    _buildFilterDropdown('Upazila', _getUpazilasForZila(tempSelectedZila), tempSelectedUpazila, (newValue) {
                      setState(() {
                        tempSelectedUpazila = newValue;
                      });
                    }),

                    SizedBox(height: 3.h),

                    // Availability Filter
                    Text(
                      'Availability',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Wrap(
                      spacing: 2.w,
                      children: _availabilityOptions.map((option) {
                        final isSelected = _selectedAvailability == option;
                        return FilterChip(
                          label: Text(option),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedAvailability = option;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    SizedBox(height: 3.h),

                    // Distance Filter
                    Text(
                      'Distance Range',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Wrap(
                      spacing: 2.w,
                      children: _distanceOptions.map((option) {
                        final isSelected = _selectedDistance == option;
                        return FilterChip(
                          label: Text(option),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedDistance = option;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),

            // Apply and Clear Buttons
            Container(
              padding: EdgeInsets.all(4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedDivision = null;
                          _selectedZila = null;
                          _selectedUpazila = null;
                          _selectedAvailability = 'All';
                          _selectedDistance = '50km';
                        });
                        _applyFilters();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                        foregroundColor: currentTheme.colorScheme.onSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                      ),
                      child: Text(
                        'Clear Filters',
                        style: currentTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedDivision = tempSelectedDivision;
                          _selectedZila = tempSelectedZila;
                          _selectedUpazila = tempSelectedUpazila;
                        });
                        _applyFilters();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentTheme.primaryColor,
                        foregroundColor: currentTheme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                      ),
                      child: Text(
                        'Apply Filters',
                        style: currentTheme.textTheme.titleMedium?.copyWith(
                          color: currentTheme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildFilterDropdown(String label, List<String> options, String? selectedValue, ValueChanged<String?> onChanged) {
    final currentTheme = Theme.of(context);
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        labelStyle: currentTheme.textTheme.bodyLarge?.copyWith(
          color: currentTheme.colorScheme.onSurfaceVariant,
        ),
      ),
      value: selectedValue,
      items: options
          .map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: currentTheme.textTheme.bodyLarge),
        );
      }).toList(),
      onChanged: onChanged,
      dropdownColor: currentTheme.colorScheme.surface,
      style: currentTheme.textTheme.bodyLarge,
    );
  }

  List<String> _getZilasForDivision(String? division) {
    if (division != null && _bangladeshLocations.containsKey(division)) {
      return _bangladeshLocations[division]!.keys.toList();
    }
    return [];
  }

  List<String> _getUpazilasForZila(String? zila) {
    if (zila != null) {
      // Find the division that contains this zila
      String? parentDivision;
      _bangladeshLocations.forEach((division, zilas) {
        if (zilas.containsKey(zila)) {
          parentDivision = division;
        }
      });
      if (parentDivision != null && _bangladeshLocations[parentParentDivision]!.containsKey(zila)) {
        return _bangladeshLocations[parentDivision]![zila]!;
      }
    }
    return [];
  }

  void _showSortModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Text(
              'Sort by',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 2.h),

            ..._sortOptions.map((option) {
              final isSelected = _sortBy == option;
              return ListTile(
                title: Text(option),
                trailing: isSelected
                    ? CustomIconWidget(
                  iconName: 'check',
                  color: AppTheme.primaryLight,
                  size: 5.w,
                )
                    : null,
                onTap: () {
                  setState(() {
                    _sortBy = option;
                  });
                  _applyFilters();
                  Navigator.pop(context);
                },
              );
            }).toList(),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showDonorProfile(Map<String, dynamic> donor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DonorProfileModalWidget(
        donor: donor,
        onCopyPhone: () => _copyPhoneNumber(donor['phone']), // Updated to copy phone
        onMessage: () => _messageDonor(donor), // This will navigate to message screen
        onReviewSubmitted: (rating, comment) { // Pass callback for review submission
          _submitReview(donor, rating, comment);
        }, onCall: () {  },
      ),
    );
  }

  void _submitReview(Map<String, dynamic> donor, double rating, String comment) {
    // For now, just show a snackbar. In a real app, this would send data to Supabase.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Review for ${donor['name']} submitted: $rating stars, "$comment"'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    // Optionally, update the local mock data to reflect the new review
    setState(() {
      final donorIndex = _allDonors.indexWhere((d) => d['id'] == donor['id']);
      if (donorIndex != -1) {
        // Ensure 'reviews' list exists before adding
        if (!_allDonors[donorIndex].containsKey('reviews')) {
          _allDonors[donorIndex]['reviews'] = [];
        }
        _allDonors[donorIndex]['reviews'].add({'rating': rating, 'comment': comment});
        // Recalculate average rating if needed
        final totalRating = _allDonors[donorIndex]['reviews'].fold(0.0, (sum, review) => sum + review['rating']);
        _allDonors[donorIndex]['rating'] = totalRating / _allDonors[donorIndex]['reviews'].length;
        _applyFilters(); // Re-apply filters to update sorting if it depends on rating
      }
    });
  }

  void _copyPhoneNumber(String? phoneNumber) async { // Made async to await Clipboard operation potentially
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

  void _messageDonor(Map<String, dynamic> donor) {
    // Navigate to chat screen with donor
    Navigator.pushNamed(
      context,
      AppRoutes.individualChatScreen, // AppRoutes ব্যবহার করা হয়েছে
      arguments: {
        'conversation_id': 'mock_conversation_${donor['id']}', // Add a mock conversation ID
        'contact_name': donor['name'],
        'contact_blood_type': donor['bloodType'],
        'contact_avatar': donor['avatar'],
        'is_online': donor['isActive'],
        'user_type': 'recipient', // Assuming the current user is a recipient for chat context
      },
    );
  }
}
