import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart'; // AppTheme এবং CustomIconWidget এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য

class RecipientEditProfilePage extends StatefulWidget {
  const RecipientEditProfilePage({Key? key}) : super(key: key);

  @override
  State<RecipientEditProfilePage> createState() => _RecipientEditProfilePageState();
}

class _RecipientEditProfilePageState extends State<RecipientEditProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _divisionController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _upazilaController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();

  String? _selectedBloodGroup;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // এখানে আপনি বর্তমান ব্যবহারকারীর ডেটা লোড করতে পারেন
    _nameController.text = "Tahsin Ibne Ismail";
    _selectedBloodGroup = "B+";
    _phoneController.text = "0123456789";
    _emailController.text = "abc@gmail.com";
    _countryController.text = "Bangladesh";
    _divisionController.text = "Chattogram";
    _districtController.text = "Lakshmipur";
    _upazilaController.text = "Lakshmipur";
    _aboutController.text = "I am a dedicated recipient looking for blood donors.";
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _countryController.dispose();
    _divisionController.dispose();
    _districtController.dispose();
    _upazilaController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  // ইনপুট ফিল্ডের ডিজাইন
  InputDecoration _inputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
    );
  }

  Future<void> _saveChanges() async {
    setState(() {
      _isLoading = true;
    });

    // সিমুলেট সেভিং ডেটা
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Changes saved successfully!')),
    );
    Navigator.pop(context); // সেভ করার পর আগের পেজে ফিরে যান
  }

  @override
  Widget build(BuildContext context) {
    // স্ট্যাটাস বারের উচ্চতা
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              width: double.infinity,
              // স্ট্যাটাস বারের উচ্চতা যোগ করা হয়েছে
              height: 15.h + statusBarHeight,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.primaryColor, // লাল ব্যাকগ্রাউন্ড
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8.w),
                  bottomRight: Radius.circular(8.w),
                  topLeft: Radius.zero, // উপরের কোণা কার্ভ সরানো হয়েছে
                  topRight: Radius.zero, // উপরের কোণা কার্ভ সরানো হয়েছে
                ),
              ),
              child: Padding(
                // স্ট্যাটাস বারের উচ্চতা যোগ করা হয়েছে
                padding: EdgeInsets.only(top: 2.h + statusBarHeight, left: 4.w, right: 4.w),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 6.w),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Profile Edit',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                      ),
                    ),
                    Spacer(), // স্পেসার যোগ করা হয়েছে যাতে এডিট আইকন ডানদিকে যায়
                    IconButton(
                      icon: CustomIconWidget(iconName: 'edit', color: Colors.white, size: 24), // এডিট আইকন
                      onPressed: () {
                        // এডিট আইকনের কাজ এখানে যোগ করুন
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 4.h),

            // Personal Info
            _buildSectionTitle('Personal Info'),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: _inputDecoration('Your name'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: 2.h),
                  DropdownButtonFormField<String>(
                    value: _selectedBloodGroup,
                    decoration: _inputDecoration('Select Blood group').copyWith(
                      suffixIcon: Icon(Icons.keyboard_arrow_down, size: 6.w),
                    ),
                    items: <String>[
                      'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
                    ].map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedBloodGroup = newValue;
                      });
                    },
                    style: Theme.of(context).textTheme.bodyLarge,
                    dropdownColor: Theme.of(context).colorScheme.surface,
                  ),
                ],
              ),
            ),
            SizedBox(height: 3.h),

            // Contact Info
            _buildSectionTitle('Contact Info'),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                children: [
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration('Phone Number'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration('Email address'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            SizedBox(height: 3.h),

            // Location Info
            _buildSectionTitle('Location Info'),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _countryController,
                          decoration: _inputDecoration('Country'),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: TextField(
                          controller: _divisionController,
                          decoration: _inputDecoration('Division'),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _districtController,
                          decoration: _inputDecoration('District/zila'),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: TextField(
                          controller: _upazilaController,
                          decoration: _inputDecoration('Upazila/ Sub....'),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 3.h),

            // About me
            _buildSectionTitle('About me'),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: TextField(
                controller: _aboutController,
                maxLines: 4,
                decoration: _inputDecoration('Write something about you.......'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            SizedBox(height: 4.h),

            // Save Changes Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: SizedBox(
                width: double.infinity,
                height: 7.h,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: _isLoading
                      ? SizedBox(
                    width: 5.w,
                    height: 5.w,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    'Save changes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
