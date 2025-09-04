import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Clipboard এর জন্য
import 'package:sizer/sizer.dart';
import 'package:image_picker/image_picker.dart'; // ImagePicker এর জন্য
import 'dart:io'; // File ব্যবহার করার জন্য
import '../../core/app_export.dart'; // AppTheme এবং CustomIconWidget এর জন্য
import '../../widgets/custom_image_widget.dart'; // CustomImageWidget এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import '../donor_edit_profile_page/donor_edit_profile_page.dart'; // DonorEditProfilePage ইম্পোর্ট করা হয়েছে

class DonorProfilePage extends StatefulWidget {
  const DonorProfilePage({Key? key}) : super(key: key);

  @override
  State<DonorProfilePage> createState() => _DonorProfilePageState();
}

class _DonorProfilePageState extends State<DonorProfilePage> {
  // Mock user data
  String _userName = "Tahsin Ibne Ismail"; // ব্যবহারকারীর নাম
  String _userBloodGroup = "B+"; // ব্যবহারকারীর ব্লাড গ্রুপ
  String _userPhone = "0123456789"; // ব্যবহারকারীর ফোন নম্বর
  String _userEmail = "abc@gmail.com"; // ব্যবহারকারীর ইমেইল
  String _userZila = "Lakshmipur";
  String _userUpazila = "Lakshmipur";
  String _userDivision = "Chattogram";
  String _userCountry = "Bangladesh";
  String _userAbout = "I am a dedicated blood donor ready to help those in need."; // ব্যবহারকারীর অ্যাবাউট সেকশন

  // প্রোফাইল পিকচারের জন্য ফাইল পাথ
  String? _profileImagePath; // নির্বাচিত ছবির পাথ

  // Donation statistics
  int _totalDonations = 0; // Total donations made
  String _lastDonationDate = "Never"; // Last donation date

  // Define custom colors to match the image precisely
  final Color _redColor = const Color(0xFFCB3131); // Main red color from the image
  final Color _darkGreyText = const Color(0xFF6A6A6A); // Darker grey for labels
  final Color _lightGreyBackground = const Color(0xFFF0F0F0); // Light grey for card backgrounds

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Colors.white, // নিশ্চিত করে সাদা ব্যাকগ্রাউন্ড
      body: SingleChildScrollView( // কন্টেন্ট স্ক্রল করার জন্য
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none, // Allow children to overflow
              children: [
                // উপরের লাল হেডার সেকশন
                Container(
                  width: double.infinity,
                  height: 30.h, // রো এবং ওভারল্যাপের জন্য উচ্চতা
                  decoration: BoxDecoration(
                    color: _redColor, // লাল ব্যাকগ্রাউন্ড
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8.w),
                      bottomRight: Radius.circular(8.w),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Profile',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 22.sp,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // প্রোফাইল পিকচারের নিচের সাদা কার্ড (ব্যাকগ্রাউন্ড কালারের সাথে ম্যাচ)
                Positioned(
                  top: 20.h, // ছবির মতো পজিশন
                  left: 4.w,
                  right: 4.w,
                  child: Container(
                    padding: EdgeInsets.only(top: 10.h, bottom: 2.h), // প্রোফাইল পিকচারের নিচের কন্টেন্টের জন্য প্যাডিং
                    decoration: BoxDecoration(
                      color: Colors.white, // প্রোফাইল পেজের ব্যাকগ্রাউন্ড কালারের সাথে ম্যাচ
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // এখানে নাম এবং ব্লাড গ্রুপ দেখানো হবে
                        Text(
                          _userName,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 20.sp,
                            color: Theme.of(context).colorScheme.onSurface, // টেক্সট কালার নিশ্চিত করা হয়েছে
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Blood Group:',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontSize: 13.sp,
                              ),
                            ),
                            SizedBox(width: 1.w),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                              decoration: BoxDecoration(
                                color: _redColor, // ব্লাড গ্রুপের জন্য লাল বক্স
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _userBloodGroup,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // প্রোফাইল পিকচার
                Positioned(
                  top: 15.h, // ছবির মতো পজিশন
                  left: 0,
                  right: 0,
                  child: Align(
                    alignment: Alignment.center,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 25.w,
                          height: 25.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: ClipOval(
                            child: _profileImagePath != null
                                ? Image.file(
                              File(_profileImagePath!), // File.path থেকে ইমেজ লোড করা হয়েছে
                              width: 25.w,
                              height: 25.w,
                              fit: BoxFit.cover,
                            )
                                : CustomImageWidget(
                              imageUrl: 'assets/images/Android Compact - 8 (2).png', // ডিফল্ট ইমেজ পাথ
                              width: 25.w,
                              height: 25.w,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _pickProfileImage, // ক্যামেরা আইকনে ক্লিক করলে ছবি আপলোড
                            child: Container(
                              padding: EdgeInsets.all(1.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: _redColor, width: 1),
                              ),
                              child: CustomIconWidget(
                                iconName: 'camera_alt',
                                color: _redColor,
                                size: 4.w,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Switch Account Icon (লাল কার্ডের বাইরে, প্রোফাইল পিকচারের উপরের সাদা কার্ডের বাম দিকে)
                Positioned(
                  top: 22.h, // ছবির মতো পজিশন
                  left: 8.w, // ছবির মতো পজিশন
                  child: IconButton(
                    icon: Image.asset(
                      'assets/images/istockphoto-1163311446-612x612-removebg-preview 1.png', // Switch icon image
                      width: 8.w,
                      height: 8.w,
                      color: _redColor, // ছবির মতো লাল রঙ
                    ),
                    onPressed: _showSwitchAccountDialog, // Switch Account পপআপ
                  ),
                ),
                // Edit Profile Icon (লাল কার্ডের বাইরে, প্রোফাইল পিকচারের উপরের সাদা কার্ডের ডান দিকে)
                Positioned(
                  top: 22.h, // ছবির মতো পজিশন
                  right: 8.w, // ছবির মতো পজিশন
                  child: IconButton(
                    icon: Image.asset(
                      'assets/images/image 6.png', // Edit icon image
                      width: 8.w,
                      height: 8.w,
                      color: _redColor, // ছবির মতো লাল রঙ
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DonorEditProfilePage()),
                      );
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h), // প্রোফাইল সেকশনের পর স্পেস
            // কন্টাক্ট ইনফো
            _buildSectionTitle('Contact Info'),
            _buildContactCard(isDark),
            // ডোনেশন স্ট্যাটিস্টিকস
            _buildSectionTitle('Donation Statistics'),
            _buildDonationStatsCard(isDark),
            // লোকেশন
            _buildSectionTitle('Location'),
            _buildLocationCard(),
            // অ্যাবাউট মি
            if (_userAbout.isNotEmpty) ...[
              _buildSectionTitle('About me'),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.surfaceDark : _lightGreyBackground, // Match image background
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _userAbout,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _darkGreyText, // Match image text color
                    ),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
            ],
            SizedBox(height: 4.h), // নিচের প্যাডিং
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 18.sp, // Font size as in the image
            color: Theme.of(context).colorScheme.onSurface, // Default text color
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : _lightGreyBackground, // Match image background
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            _buildContactDetailRow('Phone', _userPhone, Icons.phone, isDark),
            Divider(color: Theme.of(context).dividerColor.withOpacity(0.5)),
            _buildContactDetailRow('Email', _userEmail, Icons.email, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildContactDetailRow(String label, String value, IconData icon, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: icon == Icons.phone ? 'phone' : 'email',
            color: _redColor, // Red icon as in image
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _darkGreyText, // Darker grey for label
                    fontSize: 12.sp, // Smaller font for label
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface, // Match text color
                    fontSize: 14.sp, // Value font size
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$label copied!')),
              );
            },
            icon: CustomIconWidget(
              iconName: 'copy', // Copy icon
              color: _darkGreyText, // Darker grey for copy icon
              size: 5.w,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationStatsCard(bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : _lightGreyBackground, // Match image background
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    _totalDonations.toString(),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _redColor,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Total Donations',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _darkGreyText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                children: [
                  Text(
                    _lastDonationDate,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _redColor,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Last Donation',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _darkGreyText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: _lightGreyBackground, // Light grey background
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            // Location Header inside the card
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: Row(
                  children: [
                    Icon(Icons.location_on, color: _redColor, size: 6.w), // Red location icon
                    SizedBox(width: 2.w),
                    Text(
                      'Location',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 18.sp, // Matched font size
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(child: _buildLocationSubCard('Upazila', _userUpazila, Icons.location_on_outlined)), // Using location_on_outlined for Upazila
                SizedBox(width: 2.w),
                Expanded(child: _buildLocationSubCard('District', _userZila, Icons.location_city)),
              ],
            ),
            SizedBox(height: 2.w),
            Row(
              children: [
                Expanded(child: _buildLocationSubCard('Division', _userDivision, Icons.map_outlined)), // Using map_outlined for Division
                SizedBox(width: 2.w),
                Expanded(child: _buildLocationSubCard('Country', _userCountry, Icons.public)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSubCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: _redColor.withOpacity(0.05), // Lighter red background as in image
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: icon == Icons.location_on_outlined
                ? 'location_on' // Using solid location icon for Upazila
                : icon == Icons.location_city
                ? 'location_city'
                : icon == Icons.map_outlined
                ? 'map' // Using solid map icon for Division
                : 'public',
            color: _redColor, // Red icon
            size: 5.w,
          ),
          SizedBox(height: 0.5.h),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: _darkGreyText, // Darker grey for label
              fontSize: 12.sp,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  // ক্যামেরা বা গ্যালারি থেকে ছবি আপলোড করার ফাংশন
  Future<void> _pickProfileImage() async {
    final ImagePicker _picker = ImagePicker();
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library, size: 6.w),
                title: Text('Gallery', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, size: 6.w),
                title: Text('Camera', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context, ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
    if (source != null) {
      try {
        final XFile? pickedFile = await _picker.pickImage(source: source);
        if (pickedFile != null) {
          setState(() {
            _profileImagePath = pickedFile.path; // ছবির পাথ আপডেট করা হয়েছে
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Profile picture updated!')),
          );
          // এখানে আপনি নির্বাচিত ফাইলটি আপলোড করার লজিক যোগ করতে পারেন
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Image selection cancelled.')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  // অ্যাকাউন্ট সুইচ করার পপআপ দেখানোর ফাংশন
  void _showSwitchAccountDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Center(
            child: Text(
              'Switch Account',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _redColor, // Primary color for title
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Do you want to switch your account?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              SizedBox(height: 1.h),
              Text(
                'By clicking this button, you can switch your account from donor to recipient.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 3.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // পপআপ বন্ধ করুন
                        // ক্যানসেল লজিক
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                        foregroundColor: AppTheme.lightTheme.colorScheme.onSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      ),
                      child: Text(
                        'Cancel',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // পপআপ বন্ধ করুন
                        // অ্যাকাউন্ট সুইচ করার লজিক
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Account switched to Recipient!')),
                        );
                        // এখানে আপনি রিসিপিয়েন্ট ড্যাশবোর্ডে নেভিগেট করতে পারেন
                        // Navigator.pushReplacementNamed(context, '/recipient-dashboard'); // Uncomment and replace with your actual route
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _redColor, // Red button
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      ),
                      child: Text(
                        'Switch',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}