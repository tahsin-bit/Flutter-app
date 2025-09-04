import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/featured_services_widget.dart';
import './widgets/location_filter_widget.dart';
import './widgets/service_category_card_widget.dart';
import './widgets/service_provider_card_widget.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;
  String _searchQuery = '';
  String _selectedLocation = 'All Locations';
  String _selectedAvailability = 'All';

  final TextEditingController _searchController = TextEditingController();

  // Mock data for marketplace services
  final List<Map<String, dynamic>> _serviceCategories = [
    {
      'id': 'doctors',
      'title': 'Doctor Appointments',
      'icon': 'medical_services',
      'description': 'Book appointments with qualified doctors',
      'serviceCount': 150,
      'averageRating': 4.8,
      'startingPrice': 500,
      'color': const Color(0xFFE3F2FD),
      'iconColor': const Color(0xFF1976D2),
    },
    {
      'id': 'hospitals',
      'title': 'Hospital Booking',
      'icon': 'local_hospital',
      'description': 'Reserve hospital beds and services',
      'serviceCount': 85,
      'averageRating': 4.6,
      'startingPrice': 2000,
      'color': const Color(0xFFE8F5E8),
      'iconColor': const Color(0xFF388E3C),
    },
    {
      'id': 'ambulance',
      'title': 'Ambulance Booking',
      'icon': 'airport_shuttle',
      'description': 'Emergency ambulance services 24/7',
      'serviceCount': 45,
      'averageRating': 4.9,
      'startingPrice': 1200,
      'color': const Color(0xFFFFEBEE),
      'iconColor': const Color(0xFFD32F2F),
      'isEmergency': true,
    },
  ];

  final List<Map<String, dynamic>> _featuredServices = [
    {
      'id': '1',
      'type': 'doctor',
      'name': 'Dr. Sarah Ahmed',
      'specialization': 'Cardiologist',
      'hospital': 'Dhaka Medical College',
      'rating': 4.9,
      'reviewCount': 245,
      'fee': 800,
      'availability': 'Available Today',
      'distance': 2.3,
      'image':
          'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=200',
    },
    {
      'id': '2',
      'type': 'hospital',
      'name': 'Square Hospital',
      'services': 'ICU, Emergency, Surgery',
      'rating': 4.7,
      'reviewCount': 890,
      'startingPrice': 2500,
      'availability': 'Beds Available',
      'distance': 4.1,
      'image':
          'https://images.unsplash.com/photo-1586773860418-d37222d8fce3?w=200',
    },
    {
      'id': '3',
      'type': 'ambulance',
      'name': 'Emergency Plus Ambulance',
      'services': 'ICU Ambulance, Basic Life Support',
      'rating': 4.8,
      'reviewCount': 156,
      'fee': 1500,
      'availability': 'Available 24/7',
      'distance': 1.8,
      'image':
          'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=200',
      'isEmergency': true,
    },
  ];

  final List<String> _locations = [
    'All Locations',
    'Dhaka',
    'Chittagong',
    'Sylhet',
    'Rajshahi',
    'Khulna',
    'Barisal',
    'Rangpur',
    'Mymensingh',
  ];

  final List<String> _availabilityOptions = [
    'All',
    'Available Now',
    'Available Today',
    'Available Tomorrow',
    'Emergency Only',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _currentTabIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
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
            // Curved Header
            _buildCurvedHeader(context, isDark),

            // Search and Filter Section
            _buildSearchAndFilterSection(context, isDark),

            // Tab Bar
            _buildTabBar(context, isDark),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(context, isDark),
                  _buildServicesTab(context, isDark),
                  _buildEmergencyTab(context, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurvedHeader(BuildContext context, bool isDark) {
    return Container(
      height: 15.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppTheme.primaryDark, AppTheme.secondaryDark]
              : [AppTheme.primaryLight, AppTheme.secondaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          children: [
            // Header Row
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'arrow_back',
                    color: Colors.white,
                    size: 6.w,
                  ),
                ),
                SizedBox(width: 2.w),
                Text(
                  'Medical Marketplace',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showNotifications(context),
                  icon: Stack(
                    children: [
                      CustomIconWidget(
                        iconName: 'notifications',
                        color: Colors.white,
                        size: 6.w,
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 2.w,
                          height: 2.w,
                          decoration: const BoxDecoration(
                            color: Colors.yellow,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 2.h),

            // Subtitle
            Text(
              'Find and book medical services near you',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilterSection(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search doctors, hospitals, ambulances...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                    size: 5.w,
                  ),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: CustomIconWidget(
                          iconName: 'clear',
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 5.w,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Filter Row
          Row(
            children: [
              Expanded(
                child: LocationFilterWidget(
                  selectedLocation: _selectedLocation,
                  locations: _locations,
                  onLocationChanged: (location) {
                    setState(() {
                      _selectedLocation = location;
                    });
                  },
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildAvailabilityFilter(context, isDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityFilter(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedAvailability,
          isDense: true,
          icon: CustomIconWidget(
            iconName: 'expand_more',
            color: isDark
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
            size: 5.w,
          ),
          items: _availabilityOptions.map((String availability) {
            return DropdownMenuItem<String>(
              value: availability,
              child: Text(
                availability,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedAvailability = newValue;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context, bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'All Services'),
          Tab(text: 'Emergency'),
        ],
        labelColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
        unselectedLabelColor:
            isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        indicator: BoxDecoration(
          color: isDark
              ? AppTheme.primaryDark.withValues(alpha: 0.1)
              : AppTheme.primaryLight.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        dividerColor: Colors.transparent,
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context, bool isDark) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Categories
            Text(
              'Medical Services',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                childAspectRatio: 3.2,
                crossAxisSpacing: 3.w,
                mainAxisSpacing: 2.h,
              ),
              itemCount: _serviceCategories.length,
              itemBuilder: (context, index) {
                return ServiceCategoryCardWidget(
                  category: _serviceCategories[index],
                  onTap: () => _handleCategoryTap(_serviceCategories[index]),
                );
              },
            ),

            SizedBox(height: 4.h),

            // Featured Services
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Featured Services',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _currentTabIndex = 1;
                      _tabController.animateTo(1);
                    });
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            FeaturedServicesWidget(
              services: _featuredServices,
              onServiceTap: _handleServiceTap,
            ),

            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesTab(BuildContext context, bool isDark) {
    final filteredServices = _getFilteredServices();

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'All Services (${filteredServices.length})',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),
            if (filteredServices.isEmpty)
              Center(
                child: Column(
                  children: [
                    SizedBox(height: 8.h),
                    CustomIconWidget(
                      iconName: 'search_off',
                      color: isDark
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                      size: 15.w,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'No services found',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                          ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Try adjusting your search or filters',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredServices.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: EdgeInsets.only(bottom: 2.h),
                    child: ServiceProviderCardWidget(
                      service: filteredServices[index],
                      onTap: () => _handleServiceTap(filteredServices[index]),
                      onBookNow: () => _handleBookNow(filteredServices[index]),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyTab(BuildContext context, bool isDark) {
    final emergencyServices = _featuredServices
        .where((service) =>
            service['type'] == 'ambulance' || service['isEmergency'] == true)
        .toList();

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emergency Banner
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFD32F2F).withValues(alpha: 0.1),
                    const Color(0xFFB71C1C).withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFD32F2F).withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'emergency',
                    color: const Color(0xFFD32F2F),
                    size: 8.w,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Emergency Services',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD32F2F),
                        ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Available 24/7 for critical situations',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: 4.h),

            Text(
              'Emergency Services',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: emergencyServices.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  child: ServiceProviderCardWidget(
                    service: emergencyServices[index],
                    onTap: () => _handleServiceTap(emergencyServices[index]),
                    onBookNow: () => _handleBookNow(emergencyServices[index]),
                    isEmergency: true,
                  ),
                );
              },
            ),

            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredServices() {
    List<Map<String, dynamic>> filtered = List.from(_featuredServices);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((service) {
        final name = service['name'].toString().toLowerCase();
        final specialization =
            (service['specialization'] ?? service['services'] ?? '')
                .toString()
                .toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || specialization.contains(query);
      }).toList();
    }

    // Apply availability filter
    if (_selectedAvailability != 'All') {
      filtered = filtered.where((service) {
        final availability = service['availability'].toString();
        switch (_selectedAvailability) {
          case 'Available Now':
            return availability.contains('Available') &&
                !availability.contains('Tomorrow');
          case 'Available Today':
            return availability.contains('Today') ||
                availability.contains('Available');
          case 'Available Tomorrow':
            return availability.contains('Tomorrow');
          case 'Emergency Only':
            return service['isEmergency'] == true ||
                service['type'] == 'ambulance';
          default:
            return true;
        }
      }).toList();
    }

    return filtered;
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Services refreshed successfully!'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleCategoryTap(Map<String, dynamic> category) {
    setState(() {
      _currentTabIndex = 1;
      _tabController.animateTo(1);
      _searchQuery = category['title'];
      _searchController.text = category['title'];
    });
  }

  void _handleServiceTap(Map<String, dynamic> service) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;

        return AlertDialog(
          title: Text(service['name']),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (service['specialization'] != null) ...[
                Text('Specialization: ${service['specialization']}'),
                SizedBox(height: 1.h),
              ],
              if (service['services'] != null) ...[
                Text('Services: ${service['services']}'),
                SizedBox(height: 1.h),
              ],
              if (service['hospital'] != null) ...[
                Text('Hospital: ${service['hospital']}'),
                SizedBox(height: 1.h),
              ],
              Text(
                  'Rating: ${service['rating']} ⭐ (${service['reviewCount']} reviews)'),
              SizedBox(height: 1.h),
              Text('Distance: ${service['distance']} km away'),
              SizedBox(height: 1.h),
              Text('Availability: ${service['availability']}'),
              if (service['fee'] != null) ...[
                SizedBox(height: 1.h),
                Text('Fee: ৳${service['fee']}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
              if (service['startingPrice'] != null) ...[
                SizedBox(height: 1.h),
                Text('Starting from: ৳${service['startingPrice']}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleBookNow(service);
              },
              child: const Text('Book Now'),
            ),
          ],
        );
      },
    );
  }

  void _handleBookNow(Map<String, dynamic> service) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Book Service'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Book ${service['name']}?'),
              SizedBox(height: 2.h),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Preferred Date & Time',
                  hintText: 'Select date and time',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 2.h),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Special Requirements',
                  hintText: 'Any specific requirements',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('Booking request sent for ${service['name']}!'),
                    duration: const Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Confirm Booking'),
            ),
          ],
        );
      },
    );
  }

  void _showNotifications(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No new notifications'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
