import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/appointment_filters_widget.dart';
import './widgets/booking_modal_widget.dart';
import './widgets/doctor_profile_card_widget.dart';

class DoctorAppointmentBookingScreen extends StatefulWidget {
  const DoctorAppointmentBookingScreen({super.key});

  @override
  State<DoctorAppointmentBookingScreen> createState() =>
      _DoctorAppointmentBookingScreenState();
}

class _DoctorAppointmentBookingScreenState
    extends State<DoctorAppointmentBookingScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedSpecialty = 'All Specialties';
  String _selectedLocation = 'All Locations';
  String _selectedHospital = 'All Hospitals';
  String _selectedAvailability = 'All';
  String _sortBy = 'Nearest';
  bool _isLoading = false;
  List<Map<String, dynamic>> _filteredDoctors = [];

  // Mock doctors data that would come from Supabase
  final List<Map<String, dynamic>> _allDoctors = [
    {
      'id': '1',
      'name': 'Dr. Sarah Ahmed',
      'specialization': 'Cardiologist',
      'hospital': 'Dhaka Medical College',
      'location': 'Shahbagh, Dhaka',
      'distance': 2.3,
      'rating': 4.9,
      'reviewCount': 245,
      'fee': 800,
      'availability': 'Available Today',
      'nextSlot': DateTime.now().add(Duration(hours: 2)),
      'image':
          'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=200',
      'degree': 'MBBS, MD (Cardiology)',
      'experience': '15 years',
      'about':
          'Specialized in interventional cardiology with extensive experience in cardiac surgery.',
      'timeSlots': ['09:00 AM', '11:00 AM', '02:00 PM', '04:00 PM'],
      'languages': ['English', 'Bengali'],
    },
    {
      'id': '2',
      'name': 'Dr. Mohammad Rahman',
      'specialization': 'Pediatrician',
      'hospital': 'Square Hospital',
      'location': 'Panthapath, Dhaka',
      'distance': 4.1,
      'rating': 4.8,
      'reviewCount': 189,
      'fee': 600,
      'availability': 'Available Tomorrow',
      'nextSlot': DateTime.now().add(Duration(days: 1, hours: 1)),
      'image':
          'https://images.unsplash.com/photo-1582750433449-648ed127bb54?w=200',
      'degree': 'MBBS, DCH, MD (Pediatrics)',
      'experience': '12 years',
      'about': 'Expert in child healthcare and pediatric emergencies.',
      'timeSlots': ['10:00 AM', '12:00 PM', '03:00 PM', '05:00 PM'],
      'languages': ['English', 'Bengali', 'Hindi'],
    },
    {
      'id': '3',
      'name': 'Dr. Fatima Khan',
      'specialization': 'Gynecologist',
      'hospital': 'Birdem Hospital',
      'location': 'Shahbagh, Dhaka',
      'distance': 3.2,
      'rating': 4.7,
      'reviewCount': 156,
      'fee': 700,
      'availability': 'Available Today',
      'nextSlot': DateTime.now().add(Duration(hours: 4)),
      'image':
          'https://images.unsplash.com/photo-1594824709602-7b5f401654cf?w=200',
      'degree': 'MBBS, FCPS (Gynecology)',
      'experience': '10 years',
      'about':
          'Specialized in maternal and fetal medicine with focus on high-risk pregnancies.',
      'timeSlots': ['09:30 AM', '01:30 PM', '03:30 PM'],
      'languages': ['English', 'Bengali'],
    },
    {
      'id': '4',
      'name': 'Dr. Ahmed Hassan',
      'specialization': 'Orthopedic',
      'hospital': 'Popular Medical College',
      'location': 'Dhanmondi, Dhaka',
      'distance': 5.8,
      'rating': 4.6,
      'reviewCount': 203,
      'fee': 900,
      'availability': 'Available This Week',
      'nextSlot': DateTime.now().add(Duration(days: 2)),
      'image':
          'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=200',
      'degree': 'MBBS, MS (Orthopedics)',
      'experience': '18 years',
      'about':
          'Expert in joint replacement and sports injuries with international training.',
      'timeSlots': ['08:00 AM', '11:00 AM', '02:00 PM'],
      'languages': ['English', 'Bengali'],
    },
    {
      'id': '5',
      'name': 'Dr. Rashida Begum',
      'specialization': 'Dermatologist',
      'hospital': 'United Hospital',
      'location': 'Gulshan, Dhaka',
      'distance': 6.2,
      'rating': 4.8,
      'reviewCount': 134,
      'fee': 750,
      'availability': 'Available Today',
      'nextSlot': DateTime.now().add(Duration(hours: 3)),
      'image':
          'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=200',
      'degree': 'MBBS, DDV, MD (Dermatology)',
      'experience': '8 years',
      'about': 'Specialized in cosmetic dermatology and dermatopathology.',
      'timeSlots': ['10:30 AM', '01:00 PM', '04:30 PM'],
      'languages': ['English', 'Bengali'],
    },
  ];

  final List<String> _specialties = [
    'All Specialties',
    'Cardiologist',
    'Pediatrician',
    'Gynecologist',
    'Orthopedic',
    'Dermatologist',
    'General Medicine',
    'Emergency Care'
  ];

  final List<String> _locations = [
    'All Locations',
    'Dhaka',
    'Chittagong',
    'Sylhet',
    'Rajshahi'
  ];

  final List<String> _hospitals = [
    'All Hospitals',
    'Dhaka Medical College',
    'Square Hospital',
    'Birdem Hospital',
    'Popular Medical College',
    'United Hospital'
  ];

  final List<String> _availabilityOptions = [
    'All',
    'Available Today',
    'Available Tomorrow',
    'Available This Week'
  ];

  final List<String> _sortOptions = [
    'Nearest',
    'Lowest Fee',
    'Highest Rated',
    'Earliest Available'
  ];

  @override
  void initState() {
    super.initState();
    _filteredDoctors = List.from(_allDoctors);
  }

  @override
  void dispose() {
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
            Container(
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
                          'Doctor Appointments',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => _showFilterModal(context),
                          icon: CustomIconWidget(
                            iconName: 'tune',
                            color: Colors.white,
                            size: 6.w,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Book appointments with qualified doctors',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // Search and Filters
            AppointmentFiltersWidget(
              searchController: _searchController,
              selectedSpecialty: _selectedSpecialty,
              selectedLocation: _selectedLocation,
              selectedHospital: _selectedHospital,
              specialties: _specialties,
              locations: _locations,
              hospitals: _hospitals,
              onSearchChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
                _applyFilters();
              },
              onSpecialtyChanged: (value) {
                setState(() {
                  _selectedSpecialty = value;
                });
                _applyFilters();
              },
              onLocationChanged: (value) {
                setState(() {
                  _selectedLocation = value;
                });
                _applyFilters();
              },
              onHospitalChanged: (value) {
                setState(() {
                  _selectedHospital = value;
                });
                _applyFilters();
              },
            ),

            // Results Count and Sort
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_filteredDoctors.length} doctors found',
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

            // Doctors List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredDoctors.isEmpty
                      ? _buildEmptyState(context, isDark)
                      : RefreshIndicator(
                          onRefresh: _refreshDoctors,
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            itemCount: _filteredDoctors.length,
                            itemBuilder: (context, index) {
                              return Container(
                                margin: EdgeInsets.only(bottom: 2.h),
                                child: DoctorProfileCardWidget(
                                  doctor: _filteredDoctors[index],
                                  onTap: () => _showDoctorDetails(
                                      _filteredDoctors[index]),
                                  onBookNow: () => _showBookingModal(
                                      _filteredDoctors[index]),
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

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 25.w,
            height: 25.w,
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.textSecondaryDark.withValues(alpha: 0.1)
                  : AppTheme.textSecondaryLight.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'medical_services',
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
                size: 12.w,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'No Doctors Found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
          ),
          SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Text(
              'No doctors match your search criteria. Try adjusting your filters.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  void _applyFilters() {
    setState(() {
      _filteredDoctors = _allDoctors.where((doctor) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          final query = _searchQuery.toLowerCase();
          final name = doctor['name'].toString().toLowerCase();
          final specialization =
              doctor['specialization'].toString().toLowerCase();
          final hospital = doctor['hospital'].toString().toLowerCase();
          if (!name.contains(query) &&
              !specialization.contains(query) &&
              !hospital.contains(query)) {
            return false;
          }
        }

        // Specialty filter
        if (_selectedSpecialty != 'All Specialties' &&
            doctor['specialization'] != _selectedSpecialty) {
          return false;
        }

        // Location filter
        if (_selectedLocation != 'All Locations') {
          final doctorLocation = doctor['location'].toString().toLowerCase();
          final selectedLocation = _selectedLocation.toLowerCase();
          if (!doctorLocation.contains(selectedLocation)) {
            return false;
          }
        }

        // Hospital filter
        if (_selectedHospital != 'All Hospitals' &&
            doctor['hospital'] != _selectedHospital) {
          return false;
        }

        // Availability filter
        if (_selectedAvailability != 'All' &&
            doctor['availability'] != _selectedAvailability) {
          return false;
        }

        return true;
      }).toList();

      // Apply sorting
      _filteredDoctors.sort((a, b) {
        switch (_sortBy) {
          case 'Nearest':
            return a['distance'].compareTo(b['distance']);
          case 'Lowest Fee':
            return a['fee'].compareTo(b['fee']);
          case 'Highest Rated':
            return b['rating'].compareTo(a['rating']);
          case 'Earliest Available':
            final aSlot = a['nextSlot'] as DateTime;
            final bSlot = b['nextSlot'] as DateTime;
            return aSlot.compareTo(bSlot);
          default:
            return 0;
        }
      });
    });
  }

  Future<void> _refreshDoctors() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Doctors list refreshed'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showFilterModal(BuildContext context) {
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
              'Filter Doctors',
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
                            _applyFilters();
                          },
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(4.w),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Apply Filters'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  void _showDoctorDetails(Map<String, dynamic> doctor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 80.h,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Doctor Profile Section
                    DoctorProfileCardWidget(
                      doctor: doctor,
                      onTap: () {},
                      onBookNow: () {
                        Navigator.pop(context);
                        _showBookingModal(doctor);
                      },
                      showFullDetails: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingModal(Map<String, dynamic> doctor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BookingModalWidget(
        doctor: doctor,
        onBookingConfirmed: (bookingDetails) {
          Navigator.pop(context);
          _handleBookingConfirmation(doctor, bookingDetails);
        },
      ),
    );
  }

  void _handleBookingConfirmation(
      Map<String, dynamic> doctor, Map<String, dynamic> bookingDetails) {
    // In real app, this would send booking data to Supabase
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appointment booked with ${doctor['name']}!'),
        backgroundColor: AppTheme.successLight,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
