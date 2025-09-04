import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // HapticFeedback এর জন্য
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart'; // AppTheme এবং CustomIconWidget এর জন্য

class RecipientRegistration extends StatefulWidget {
  const RecipientRegistration({Key? key}) : super(key: key);

  @override
  State<RecipientRegistration> createState() => _RecipientRegistrationState();
}

class _RecipientRegistrationState extends State<RecipientRegistration> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _selectedBloodGroup; // ব্লাড গ্রুপের জন্য
  bool _passwordVisible = false; // পাসওয়ার্ড ভিজিবিলিটি টগল করার জন্য
  bool _confirmPasswordVisible = false; // কনফার্ম পাসওয়ার্ড ভিজিবিলিটি টগল করার জন্য

  bool _isLoading = false;
  bool _hasUnsavedChanges = false; // এই ভেরিয়েবলটি বর্তমানে ব্যবহৃত হচ্ছে না, তবে রাখা হয়েছে।

  // Mock registration data for demonstration
  final List<Map<String, dynamic>> mockUsers = [
    {
      "id": 1,
      "name": "Sarah Ahmed",
      "phone": "+880 1712-345-678",
      "type": "recipient",
      "emergencyContact": "+880 1812-345-678",
      "registrationDate": DateTime.now().subtract(Duration(days: 30)),
    },
    {
      "id": 2,
      "name": "Karim Rahman",
      "phone": "+880 1912-345-679",
      "type": "recipient",
      "emergencyContact": "+880 1612-345-679",
      "registrationDate": DateTime.now().subtract(Duration(days: 15)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _requestLocationPermission() async {
    // Simulate location permission request
    await Future.delayed(Duration(milliseconds: 500));
  }

  Future<void> _handleFormSubmission() async {
    // ভ্যালিডেশন লজিক
    if (_nameController.text.isEmpty ||
        _selectedBloodGroup == null ||
        _phoneController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showErrorDialog('Validation Error', 'All fields are required.');
      return;
    }

    // ইমেইল ভ্যালিডেশন
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(_emailController.text)) {
      _showErrorDialog('Validation Error', 'Please enter a valid email address.');
      return;
    }

    // ফোন নম্বর ভ্যালিডেশন (বাংলাদেশের ফরম্যাট)
    // উদাহরণ: +8801XXXXXXXXX অথবা 01XXXXXXXXX
    if (!RegExp(r'^(?:\+8801|01)\d{9}$').hasMatch(_phoneController.text)) {
      _showErrorDialog('Validation Error', 'Please enter a valid Bangladeshi phone number (e.g., +8801xxxxxxxxx or 01xxxxxxxxx).');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorDialog('Password Mismatch', 'Password and Confirm Password do not match.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate Supabase registration
      await Future.delayed(Duration(seconds: 2));

      // Check for duplicate phone numbers
      final existingUser = mockUsers.any((user) =>
      (user["phone"] as String).replaceAll(RegExp(r'[^\d]'), '') ==
          _phoneController.text.replaceAll(RegExp(r'[^\d]'), ''));

      if (existingUser) {
        _showErrorDialog('Phone number already registered',
            'This phone number is already associated with an account. Please use a different number or try to recover your account.');
        return;
      }

      // Simulate successful registration
      final newUser = {
        "id": mockUsers.length + 1,
        "name": _nameController.text,
        "phone": _phoneController.text,
        "email": _emailController.text,
        "password": _passwordController.text, // সাধারণত পাসওয়ার্ড সেভ করা হয় না, হ্যাশ করা হয়
        "type": "recipient",
        "registrationDate": DateTime.now(),
      };

      mockUsers.add(newUser);

      // Show success and navigate
      _showSuccessDialog();
    } catch (e) {
      _showErrorDialog('Registration Failed',
          'Unable to create your account. Please check your internet connection and try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppTheme.successDark
                  : AppTheme.getSuccessColor(true),
              size: 6.w,
            ),
            SizedBox(width: 3.w),
            Text('Account Created!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your recipient account has been successfully created.'),
            SizedBox(height: 2.h),
            Text(
              'Next steps:',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.primaryDark
                      : AppTheme.lightTheme.primaryColor,
                  size: 4.w,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'Enable location services for better donor matching',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/recipient-dashboard');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Continue to Dashboard'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
              size: 6.w,
            ),
            SizedBox(width: 3.w),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmation() {
    if (!_hasUnsavedChanges) {
      Navigator.pop(context);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Discard Changes?'),
        content:
        Text('You have unsaved changes. Are you sure you want to leave?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pop(context);
            },
            child: Text(
              'Discard',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  // ছবির মতো ইনপুট ফিল্ডের ডিজাইন
  InputDecoration _inputDecoration(String hintText, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h), // রেসপনসিভ প্যাডিং
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none, // বর্ডার সরিয়ে দেওয়া হয়েছে
      ),
      filled: true,
      fillColor: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.3), // হালকা ধূসর ব্যাকগ্রাউন্ড
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _showExitConfirmation();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.primaryColor, // ছবির মতো লাল ব্যাকগ্রাউন্ড
        body: SafeArea(
          child: Stack(
            children: [
              // হেডার সেকশন (ছবির মতো)
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: 15.h, // হেডারের জন্য পর্যাপ্ত উচ্চতা
                  width: 100.w,
                  color: AppTheme.lightTheme.primaryColor, // লাল ব্যাকগ্রাউন্ড
                  padding: EdgeInsets.only(top: 1.h, left: 4.w, right: 4.w, bottom: 6.h,),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 6.w), // ব্যাক বাটন
                        onPressed: () => Navigator.pop(context),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Recipient',
                        style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 24.sp, // রেসপনসিভ ফন্ট সাইজ
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // ফর্ম এবং অন্যান্য উপাদান সহ সাদা কার্ড
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 85.h, // কার্ডের রেসপনসিভ হাইট (100h - 15h = 85h)
                  width: 100.w, // সম্পূর্ণ প্রস্থ
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(8.w)), // উপরের কোণা গোলাকার
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h), // রেসপনসিভ প্যাডিং
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // বাম দিকে অ্যালাইন করা
                      children: [
                        // Name
                        Text(
                          'Name',
                          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        TextField(
                          controller: _nameController,
                          decoration: _inputDecoration('Your name'),
                          style: AppTheme.lightTheme.textTheme.bodyLarge,
                        ),
                        SizedBox(height: 2.h),

                        // Blood Group
                        Text(
                          'Blood group',
                          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        DropdownButtonFormField<String>(
                          value: _selectedBloodGroup,
                          decoration: _inputDecoration('Select Blood group'),
                          items: <String>[
                            'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
                          ].map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value, style: AppTheme.lightTheme.textTheme.bodyLarge),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedBloodGroup = newValue;
                            });
                          },
                          style: AppTheme.lightTheme.textTheme.bodyLarge,
                          icon: Icon(Icons.keyboard_arrow_down, size: 6.w), // রেসপনসিভ আইকন সাইজ
                          dropdownColor: AppTheme.lightTheme.colorScheme.surface, // ড্রপডাউন মেনুর ব্যাকগ্রাউন্ড
                        ),
                        SizedBox(height: 2.h),

                        // Phone Number
                        Text(
                          'Phone Number',
                          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone, // ফোন কিবোর্ড
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^[0-9+]+$'))], // শুধু সংখ্যা এবং + চিহ্ন
                          decoration: _inputDecoration('Phone Number'),
                          style: AppTheme.lightTheme.textTheme.bodyLarge,
                        ),
                        SizedBox(height: 2.h),

                        // Email
                        Text(
                          'Email',
                          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress, // ইমেইল কিবোর্ড
                          decoration: _inputDecoration('Email address'),
                          style: AppTheme.lightTheme.textTheme.bodyLarge,
                        ),
                        SizedBox(height: 2.h),

                        // Password
                        Text(
                          'Password',
                          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        TextField(
                          controller: _passwordController,
                          obscureText: !_passwordVisible,
                          decoration: _inputDecoration(
                            'Create Password',
                            suffixIcon: IconButton(
                              icon: Icon(
                                _passwordVisible ? Icons.visibility : Icons.visibility_off,
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                                size: 5.w,
                              ),
                              onPressed: () {
                                setState(() {
                                  _passwordVisible = !_passwordVisible;
                                });
                              },
                            ),
                          ),
                          style: AppTheme.lightTheme.textTheme.bodyLarge,
                        ),
                        SizedBox(height: 2.h),

                        // Confirm Password
                        Text(
                          'Confirm Password',
                          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        TextField(
                          controller: _confirmPasswordController,
                          obscureText: !_confirmPasswordVisible,
                          decoration: _inputDecoration(
                            'Confirm Password',
                            suffixIcon: IconButton(
                              icon: Icon(
                                _confirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                                size: 5.w,
                              ),
                              onPressed: () {
                                setState(() {
                                  _confirmPasswordVisible = !_confirmPasswordVisible;
                                });
                              },
                            ),
                          ),
                          style: AppTheme.lightTheme.textTheme.bodyLarge,
                        ),
                        SizedBox(height: 4.h),

                        // Create Account Button
                        SizedBox(
                          width: double.infinity,
                          height: 7.h,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleFormSubmission,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.lightTheme.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 5, // শ্যাডো যোগ করা হয়েছে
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
                              'Create Account',
                              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h), // নিচের দিকে কিছু স্পেস
                      ],
                    ),
                  ),
                ),
              ),
              // লোডিং ওভারলে
              if (_isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            color: AppTheme.lightTheme.primaryColor,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Processing...',
                            style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
