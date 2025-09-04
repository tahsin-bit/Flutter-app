import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Google Maps এর জন্য
import 'package:geolocator/geolocator.dart'; // লোকেশন পাওয়ার জন্য
import 'package:flutter/services.dart'; // Clipboard এর জন্য
import 'package:url_launcher/url_launcher.dart'; // For making phone calls
import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import '../../widgets/donor_profile_modal_widget.dart';
import '../find_donors_screen/widgets/donor_profile_modal_widget.dart'; // DonorProfileModalWidget ইম্পোর্ট করা হয়েছে

class DonorsMapPage extends StatefulWidget {
  const DonorsMapPage({Key? key}) : super(key: key);

  @override
  State<DonorsMapPage> createState() => _DonorMapPageState();
}

class _DonorMapPageState extends State<DonorsMapPage> {
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  final String _googleMapsApiKey = "AIzaSyCDsm3RSogOBs3DIonQ38BfRPSe4ChMA10"; // আপনার দেওয়া API Key

  // Mock data for emergency blood requests (copied from DonorDashboard for self-containment)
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
      "latitude": 23.7608, // Example latitude
      "longitude": 90.3689, // Example longitude (Farmgate)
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
      "latitude": 23.8041, // Example latitude
      "longitude": 90.4145, // Example longitude (Mirpur)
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
      "latitude": 23.7949, // Example latitude
      "longitude": 90.4155, // Example longitude (Gulshan)
    }
  ];

  Set<Marker> _markers = {};
  String? _selectedDivision;
  String? _selectedZila;
  String? _selectedUpazila;

  // Comprehensive mock location data for Bangladesh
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

  @override
  void initState() {
    super.initState();
    _determinePositionAndSetMarkers();
  }

  // Function to get current location and set markers
  Future<void> _determinePositionAndSetMarkers() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location services are disabled.')),
      );
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location permissions are denied')),
        );
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location permissions are permanently denied, we cannot request permissions.')),
      );
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
      _addMarkers(); // Set markers after getting current position
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (_currentPosition != null) {
      _mapController?.animateCamera(CameraUpdate.newLatLng(_currentPosition!));
    }
  }

  void _addMarkers() {
    _markers.clear();
    // Add a marker for current location
    if (_currentPosition != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('currentLocation'),
          position: _currentPosition!,
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    }

    // Add markers for emergency requests based on filters
    final filteredRequests = _emergencyRequests.where((request) {
      bool matchesDivision = _selectedDivision == null || request['division'] == _selectedDivision;
      bool matchesZila = _selectedZila == null || request['zila'] == _selectedZila;
      bool matchesUpazila = _selectedUpazila == null || request['upazila'] == _selectedUpazila;
      return matchesDivision && matchesZila && matchesUpazila;
    }).toList();

    for (var request in filteredRequests) {
      _markers.add(
        Marker(
          markerId: MarkerId(request['id']),
          position: LatLng(request['latitude'], request['longitude']),
          infoWindow: InfoWindow(
            title: '${request['patientName']} (${request['bloodType']})',
            // Updated snippet to include more request details
            snippet: 'Location: ${request['location']}\nHospital: ${request['hospital']}\nUrgency: ${request['urgency']}',
            onTap: () => _showRequestDetails(request), // Tap on info window to open details
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    setState(() {}); // Refresh the map with new markers
  }

  // Helper function to copy phone number (from DonorProfileModalWidget)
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

  // Helper function to message recipient (from DonorProfileModalWidget)
  void _messageRecipient(Map<String, dynamic> recipient) {
    // Navigator.pushNamed(
    //   context,
    //   AppRoutes.individualChatScreen, // Assuming you have this route
    //   arguments: {
    //     'conversation_id': 'mock_conversation_${recipient['id']}',
    //     'contact_name': recipient['patientName'],
    //     'contact_blood_type': recipient['bloodType'],
    //     'contact_avatar': recipient['avatar'],
    //     'is_online': true,
    //     'user_type': 'donor', // Assuming current user is donor
    //   },
    // );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Messaging ${recipient['patientName']}... (Functionality not fully implemented here)')),
    );
  }

  // Helper function to call recipient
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

  // রিসিপিয়েন্টের রিকোয়েস্ট বিস্তারিত দেখানোর ফাংশন
  void _showRequestDetails(Map<String, dynamic> request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the modal to take up more height
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.w),
                    child: CustomImageWidget(
                      imageUrl: request['avatar'],
                      width: 15.w,
                      height: 15.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request['patientName'],
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              'Blood Type: ',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              request['bloodType'],
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Icon(Icons.location_on, size: 4.w, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Text(
                      request['location'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  Icon(Icons.local_hospital, size: 4.w, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Text(
                      request['hospital'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  Icon(Icons.access_time, size: 4.w, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Text(
                      'Requested: ${request['requestTime']}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  Icon(Icons.warning, size: 4.w, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Text(
                      'Urgency: ${request['urgency']}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _callRecipient(request['phone']),
                    icon: Icon(Icons.call, size: 5.w),
                    label: Text('Call'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _messageRecipient(request),
                    icon: Icon(Icons.message, size: 5.w),
                    label: Text('Message'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true, // Allows content to go behind the app bar
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _currentPosition ?? const LatLng(23.7949, 90.4155), // Default to Dhaka if location not found
              zoom: 12.0,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
            mapType: MapType.normal, // Default map type
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 2.h, // Adjust based on status bar and desired padding
            right: 4.w,
            child: Container(
              decoration: BoxDecoration(
                color: currentTheme.primaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.filter_list, color: Colors.white, size: 7.w), // Filter icon
                onPressed: _showFilterModal, // Show filter options in a modal
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterModal() {
    final currentTheme = Theme.of(context);
    String? tempSelectedDivision = _selectedDivision;
    String? tempSelectedZila = _selectedZila;
    String? tempSelectedUpazila = _selectedUpazila;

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Requests by Area',
                    style: currentTheme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: currentTheme.primaryColor,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  _buildFilterDropdown('Division', _bangladeshLocations.keys.toList(), tempSelectedDivision, (newValue) {
                    setModalState(() {
                      tempSelectedDivision = newValue;
                      tempSelectedZila = null; // Reset Zila when Division changes
                      tempSelectedUpazila = null; // Reset Upazila when Division changes
                    });
                  }),
                  SizedBox(height: 2.h),
                  _buildFilterDropdown('Zila', _getZilasForDivision(tempSelectedDivision), tempSelectedZila, (newValue) {
                    setModalState(() {
                      tempSelectedZila = newValue;
                      tempSelectedUpazila = null; // Reset Upazila when Zila changes
                    });
                  }),
                  SizedBox(height: 2.h),
                  _buildFilterDropdown('Upazila', _getUpazilasForZila(tempSelectedZila), tempSelectedUpazila, (newValue) {
                    setModalState(() {
                      tempSelectedUpazila = newValue;
                    });
                  }),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setModalState(() {
                              tempSelectedDivision = null;
                              tempSelectedZila = null;
                              tempSelectedUpazila = null;
                            });
                            setState(() {
                              _selectedDivision = null;
                              _selectedZila = null;
                              _selectedUpazila = null;
                            });
                            _addMarkers();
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
                            _addMarkers();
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
                  SizedBox(height: 2.h),
                ],
              ),
            );
          },
        );
      },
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
      if (parentDivision != null && _bangladeshLocations[parentDivision]!.containsKey(zila)) {
        return _bangladeshLocations[parentDivision]![zila]!;
      }
    }
    return [];
  }
}