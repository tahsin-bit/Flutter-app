import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // HapticFeedback এর জন্য
import 'package:sizer/sizer.dart';
import 'package:image_picker/image_picker.dart'; // image_picker প্যাকেজ ইম্পোর্ট করা হয়েছে

import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য

class DonorRegistration extends StatefulWidget {
  const DonorRegistration({super.key});

  @override
  State<DonorRegistration> createState() => _DonorRegistrationState();
}

class _DonorRegistrationState extends State<DonorRegistration> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController(); // Confirm Password এর জন্য নতুন কন্ট্রোলার

  String? _selectedBloodGroup;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false; // Confirm Password ভিজিবিলিটি টগল করার জন্য
  bool _isLoading = false;

  DateTime? _selectedDate; // জন্ম তারিখের জন্য
  String? _birthIdFileName; // নির্বাচিত জন্ম আইডি ফাইলের নাম সংরক্ষণের জন্য

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.lightTheme.primaryColor, // আপনার থিমের প্রাইমারি কালার
              onPrimary: Colors.white,
              onSurface: AppTheme.lightTheme.colorScheme.onSurface,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.lightTheme.primaryColor, // বাটনের টেক্সট কালার
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // জন্ম আইডি ফাইল আপলোড করার ফাংশন
  Future<void> _pickBirthIdFile() async {
    final ImagePicker _picker = ImagePicker();

    // ব্যবহারকারীকে গ্যালারি বা ক্যামেরা থেকে বেছে নেওয়ার জন্য একটি বটম শীট দেখানো হচ্ছে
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
            _birthIdFileName = pickedFile.name;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Selected file: ${_birthIdFileName!}')),
          );
          // এখানে আপনি নির্বাচিত ফাইলটি আপলোড করার লজিক যোগ করতে পারেন (যেমন Supabase storage)
        } else {
          setState(() {
            _birthIdFileName = null; // ফাইল নির্বাচন বাতিল হলে নাম মুছে ফেলা হয়
          });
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

  // ফর্ম সাবমিশন হ্যান্ডেল করার ফাংশন
  Future<void> _registerDonor() async {
    // ফর্মের সকল ভ্যালিডেটর ট্রিগার করা
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // জন্ম আইডি ফাইল এবং জন্ম তারিখের জন্য ম্যানুয়াল ভ্যালিডেশন
    if (_birthIdFileName == null) {
      _showErrorDialog('Validation Error', 'Please upload your Birth ID.');
      return;
    }
    if (_selectedDate == null) {
      _showErrorDialog('Validation Error', 'Please set your Birthday Date.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Simulate Supabase registration
      await Future.delayed(Duration(seconds: 3));

      // Mock registration data
      final registrationData = {
        'name': _nameController.text,
        'mobile': _mobileController.text,
        'email': _emailController.text,
        'blood_group': _selectedBloodGroup,
        'birth_date': _selectedDate?.toIso8601String(), // জন্ম তারিখ যোগ করা হয়েছে
        'password': _passwordController.text, // সাধারণত পাসওয়ার্ড সেভ করা হয় না, হ্যাশ করা হয়
        'user_type': 'donor',
        'created_at': DateTime.now().toIso8601String(),
        'birth_id_file': _birthIdFileName, // নির্বাচিত ফাইলের নাম যোগ করা হয়েছে
      };

      // Show success animation
      _showSuccessDialog();
    } catch (e) {
      _showErrorDialog('Registration failed. Please try again.', '');
    } finally {
      if (mounted) { // নিশ্চিত করা হচ্ছে যে উইজেটটি মাউন্ট করা আছে
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // CustomIconWidget ব্যবহার করা হয়েছে
            CustomIconWidget(
              iconName: 'check_circle', // আপনার AppTheme এ 'check_circle' আইকন থাকতে হবে
              color: AppTheme.getSuccessColor(true), // আপনার থিমের সফলতার রঙ
              size: 15.w, // রেসপনসিভ সাইজ
            ),
            SizedBox(height: 3.h),
            Text(
              'Registration Successful!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              'Welcome to Roktalap! You can now start helping save lives by donating blood.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/donor-dashboard');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Continue'),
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
            // CustomIconWidget ব্যবহার করা হয়েছে
            CustomIconWidget(
              iconName: 'error_outline', // আপনার AppTheme এ 'error_outline' আইকন থাকতে হবে
              color: Theme.of(context).colorScheme.error,
              size: 6.w, // রেসপনসিভ সাইজ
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

  // WillPopScope এর জন্য (ছবির লেআউটে সরাসরি ব্যবহৃত হচ্ছে না)
  Future<bool> _onWillPop() async {
    // এখানে আপনার আনসেভড চেঞ্জেসের লজিক থাকবে
    return (await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Discard Changes?'),
        content: Text(
            'You have unsaved changes. Are you sure you want to go back?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Discard'),
          ),
        ],
      ),
    )) ??
        false;
  }

  // ছবির মতো ইনপুট ফিল্ডের ডিজাইন
  InputDecoration _inputDecoration(String hintText, {Widget? prefixIcon, Widget? suffixIcon}) {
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
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // ব্যাক বাটন চাপলে পপ হবে না, _onWillPop হ্যান্ডেল করবে
      onPopInvoked: (didPop) async { // async যোগ করা হয়েছে
        if (!didPop) {
          final shouldPop = await _onWillPop(); // await যোগ করা হয়েছে
          if (shouldPop) {
            Navigator.pop(context);
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.primaryColor, // ছবির মতো গাঢ় লাল ব্যাকগ্রাউন্ড
        body: SafeArea(
          child: Stack(
            children: [
              // হেডার সেকশন (ছবির মতো)
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: 15.h, // হেডারের জন্য পর্যাপ্ত উচ্চতা
                  width: 100.w,
                  color: AppTheme.lightTheme.primaryColor, // গাঢ় লাল ব্যাকগ্রাউন্ড
                  padding: EdgeInsets.only(top: 2.h, left: 4.w, right: 4.w, bottom: 6.h,),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 6.w), // ব্যাক বাটন
                        onPressed: () async {
                          if (await _onWillPop()) {
                            Navigator.pop(context);
                          }
                        },
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Donor',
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
                    child: Form(
                      key: _formKey,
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
                          TextFormField(
                            controller: _nameController,
                            decoration: _inputDecoration('Your name'),
                            style: AppTheme.lightTheme.textTheme.bodyLarge,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Name is required.';
                              }
                              return null;
                            },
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
                            // এখানে রক্ত আইকন যোগ করা হয়েছে
                            decoration: _inputDecoration(
                              'Select Blood group',
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(3.w),
                                child: Icon(
                                  Icons.bloodtype, // রক্ত আইকন
                                  color: AppTheme.lightTheme.primaryColor, // আইকনের রঙ থিমের প্রাইমারি কালার
                                  size: 5.w,
                                ),
                              ),
                            ),
                            items: <String>[
                              'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
                            ].map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Row( // Row ব্যবহার করে আইকন এবং টেক্সট পাশাপাশি রাখা হয়েছে
                                  children: [
                                    Icon(
                                      Icons.bloodtype, // রক্ত আইকন
                                      color: AppTheme.lightTheme.primaryColor, // আইকনের রঙ থিমের প্রাইমারি কালার
                                      size: 4.w, // আইকনের সাইজ
                                    ),
                                    SizedBox(width: 2.w), // আইকন এবং টেক্সটের মধ্যে স্পেস
                                    Text(value, style: AppTheme.lightTheme.textTheme.bodyLarge),
                                  ],
                                ),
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
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Blood group is required.';
                              }
                              return null;
                            },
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
                          TextFormField(
                            controller: _mobileController,
                            keyboardType: TextInputType.phone, // ফোন কিবোর্ড
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^[0-9+]+$'))], // শুধু সংখ্যা এবং + চিহ্ন
                            decoration: _inputDecoration('Phone Number'),
                            style: AppTheme.lightTheme.textTheme.bodyLarge,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Phone number is required.';
                              }
                              if (!RegExp(r'^(?:\+8801|01)\d{9}$').hasMatch(value)) {
                                return 'Enter a valid Bangladeshi phone number.';
                              }
                              return null;
                            },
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
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress, // ইমেইল কিবোর্ড
                            decoration: _inputDecoration('Email address'),
                            style: AppTheme.lightTheme.textTheme.bodyLarge,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Email is required.';
                              }
                              if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value)) {
                                return 'Please enter a valid email address.';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),

                          // Additional Information Header
                          Text(
                            'Additional Information',
                            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.lightTheme.colorScheme.onSurface,
                            ),
                          ),
                          SizedBox(height: 1.h),

                          // Upload Birth Id (Custom Field)
                          GestureDetector(
                            onTap: _pickBirthIdFile, // ফাইল পিকার ফাংশন কল করা হয়েছে
                            child: Container(
                              height: 7.h, // রেসপনসিভ হাইট
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              decoration: BoxDecoration(
                                color: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.upload_file, color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6), size: 5.w),
                                  SizedBox(width: 3.w),
                                  Expanded( // টেক্সট ওভারফ্লো এড়াতে Expanded ব্যবহার করা হয়েছে
                                    child: Text(
                                      _birthIdFileName ?? 'Upload Birth Id', // নির্বাচিত ফাইলের নাম দেখাবে
                                      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                                        color: _birthIdFileName == null
                                            ? AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6)
                                            : AppTheme.lightTheme.colorScheme.onSurface,
                                      ),
                                      overflow: TextOverflow.ellipsis, // টেক্সট লম্বা হলে ... দেখাবে
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 2.h),

                          // Set Your Birthday Date (Custom Field)
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: Container(
                              height: 7.h, // রেসপনসিভ হাইট
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              decoration: BoxDecoration(
                                color: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today, color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6), size: 5.w),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: Text(
                                      _selectedDate == null
                                          ? 'Set Your Birthday Date'
                                          : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                                      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                                        color: _selectedDate == null
                                            ? AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6)
                                            : AppTheme.lightTheme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            decoration: _inputDecoration(
                              'Create Password',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                                  size: 5.w,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            style: AppTheme.lightTheme.textTheme.bodyLarge,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password is required.';
                              }
                              if (value.length < 8) {
                                return 'Password must be at least 8 characters.';
                              }
                              if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>])').hasMatch(value)) {
                                return 'Password must contain uppercase, lowercase, number, and special character.';
                              }
                              return null;
                            },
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
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: !_isConfirmPasswordVisible,
                            decoration: _inputDecoration(
                              'Confirm Password',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                                  size: 5.w,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Confirm password is required.';
                              }
                              if (value != _passwordController.text) {
                                return 'Passwords do not match.';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 4.h),

                          // Create Account Button
                          SizedBox(
                            width: double.infinity,
                            height: 7.h,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _registerDonor,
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
