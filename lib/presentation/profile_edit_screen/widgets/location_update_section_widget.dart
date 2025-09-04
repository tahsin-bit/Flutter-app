import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class LocationUpdateSectionWidget extends StatelessWidget {
  final String? currentLocation;
  final Function(String) onLocationUpdated;

  const LocationUpdateSectionWidget({
    super.key,
    this.currentLocation,
    required this.onLocationUpdated,
  });

  Future<void> _showLocationUpdateModal(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LocationUpdateModal(
        currentLocation: currentLocation,
        onLocationUpdated: onLocationUpdated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        SizedBox(height: 2.h),
        GestureDetector(
          onTap: () => _showLocationUpdateModal(context),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).dividerColor,
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'location_on',
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Location',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.7),
                            ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        currentLocation ?? 'Location not set',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: currentLocation != null
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.6),
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Update',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LocationUpdateModal extends StatefulWidget {
  final String? currentLocation;
  final Function(String) onLocationUpdated;

  const _LocationUpdateModal({
    this.currentLocation,
    required this.onLocationUpdated,
  });

  @override
  State<_LocationUpdateModal> createState() => _LocationUpdateModalState();
}

class _LocationUpdateModalState extends State<_LocationUpdateModal> {
  final _searchController = TextEditingController();
  bool _isLoadingCurrentLocation = false;
  String? _errorMessage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingCurrentLocation = true;
      _errorMessage = null;
    });

    try {
      // Check location permission
      final status = await Permission.location.request();
      if (!status.isGranted) {
        setState(() {
          _errorMessage = 'Location permission is required';
        });
        return;
      }

      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = 'Please enable location services';
        });
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // In a real app, you would use reverse geocoding to get address
      // For now, we'll use mock coordinates to address conversion
      String locationName = await _getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      widget.onLocationUpdated(locationName);
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to get current location';
      });
    } finally {
      setState(() {
        _isLoadingCurrentLocation = false;
      });
    }
  }

  Future<String> _getAddressFromCoordinates(double lat, double lng) async {
    // Mock reverse geocoding - in real app, use Google Maps API or similar
    await Future.delayed(Duration(seconds: 1));

    // Sample addresses based on approximate coordinates
    final mockAddresses = [
      'Gulshan, Dhaka, Bangladesh',
      'Dhanmondi, Dhaka, Bangladesh',
      'Uttara, Dhaka, Bangladesh',
      'Mirpur, Dhaka, Bangladesh',
      'Chittagong, Bangladesh',
      'Sylhet, Bangladesh',
    ];

    return mockAddresses[DateTime.now().millisecond % mockAddresses.length];
  }

  void _searchLocation() {
    if (_searchController.text.trim().isEmpty) return;

    // In real app, implement Google Places API search
    widget.onLocationUpdated(_searchController.text.trim());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 3.h),

          Text(
            'Update Location',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 3.h),

          // Search location field
          TextFormField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search for a location...',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'search',
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  size: 20,
                ),
              ),
              suffixIcon: GestureDetector(
                onTap: _searchLocation,
                child: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'send',
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                ),
              ),
            ),
            onFieldSubmitted: (_) => _searchLocation(),
          ),

          SizedBox(height: 3.h),

          // Divider
          Row(
            children: [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  'OR',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                ),
              ),
              Expanded(child: Divider()),
            ],
          ),

          SizedBox(height: 3.h),

          // Get current location button
          SizedBox(
            width: double.infinity,
            height: 6.h,
            child: ElevatedButton.icon(
              onPressed: _isLoadingCurrentLocation ? null : _getCurrentLocation,
              icon: _isLoadingCurrentLocation
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : CustomIconWidget(
                      iconName: 'my_location',
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 20,
                    ),
              label: Text(
                _isLoadingCurrentLocation
                    ? 'Getting Location...'
                    : 'Use Current Location',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
              ),
            ),
          ),

          // Error message
          if (_errorMessage != null) ...[
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color:
                    Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'error',
                    color: Theme.of(context).colorScheme.error,
                    size: 16,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          SizedBox(height: 2.h),
        ],
      ),
    );
  }
}
