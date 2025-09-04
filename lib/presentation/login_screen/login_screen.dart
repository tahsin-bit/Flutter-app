import 'dart:ui'; // ImageFilter ব্যবহারের জন্য

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart'; // AppTheme এর জন্য
import './widgets/curved_header_widget.dart'; // CurvedHeaderWidget এর জন্য
// আপনার LoginFormWidget, SocialLoginWidget, RegisterLinkWidget এর কোড ছবির সাথে মিলিয়ে পরিবর্তন করা হবে।
// তাই এখানে এদের ইম্পোর্ট রাখা হয়েছে, কিন্তু এদের ভেতরের লজিক এই ফাইল থেকে সরানো হবে।
// './widgets/login_form_widget.dart'; // এই উইজেটটি এখন এই ফাইলের মধ্যেই বিল্ড করা হবে।
// './widgets/register_link_widget.dart'; // এই উইজেটটি এখন এই ফাইলের মধ্যেই বিল্ড করা হবে।
// './widgets/social_login_widget.dart'; // এই উইজেটটি এখন এই ফাইলের মধ্যেই বিল্ড করা হবে।


class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isBiometricAvailable = false;
  String _lastUsedEmail = '';
  bool _passwordVisible = false; // পাসওয়ার্ড ভিজিবিলিটি টগল করার জন্য

  // Mock credentials for testing
  final Map<String, Map<String, dynamic>> _mockCredentials = {
    'donor@test.com': {
      'password': 'donor123',
      'type': 'donor',
      'name': 'Dr. Ahmed Rahman',
    },
    'recipient@test.com': {
      'password': 'recipient123',
      'type': 'recipient',
      'name': 'Fatima Khan',
    },
    '01712345678': {
      'password': 'phone123',
      'type': 'donor',
      'name': 'Mohammad Ali',
    },
    '+8801987654321': {
      'password': 'mobile123',
      'type': 'recipient',
      'name': 'Rashida Begum',
    },
  };

  @override
  void initState() {
    super.initState();
    _loadLastUsedEmail();
    _checkBiometricAvailability();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadLastUsedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _lastUsedEmail = prefs.getString('last_used_email') ?? '';
        _emailController.text = _lastUsedEmail; // শেষ ব্যবহৃত ইমেইল ইনপুট ফিল্ডে সেট করা
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _saveLastUsedEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_used_email', email);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasLoggedInBefore = prefs.getBool('has_logged_in_before') ?? false;
      setState(() {
        _isBiometricAvailable = hasLoggedInBefore;
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);

    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      final email = _emailController.text.toLowerCase().trim();
      final password = _passwordController.text;

      // Check mock credentials
      final credentials = _mockCredentials[email];

      if (credentials != null && credentials['password'] == password) {
        // Save login state
        await _saveLastUsedEmail(email);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('has_logged_in_before', true);
        await prefs.setString('user_type', credentials['type']);
        await prefs.setString('user_name', credentials['name']);

        // Success haptic feedback
        HapticFeedback.lightImpact();

        // Show success message
        Fluttertoast.showToast(
          msg: 'Welcome back, ${credentials['name']}!',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: AppTheme.getSuccessColor(true),
          textColor: Colors.white,
        );

        // Navigate based on user type
        if (credentials['type'] == 'donor') {
          Navigator.pushReplacementNamed(context, '/donor-dashboard');
        } else {
          Navigator.pushReplacementNamed(context, '/recipient-dashboard');
        }
      } else {
        // Invalid credentials
        HapticFeedback.heavyImpact();
        _showErrorDialog('Invalid Credentials',
            'The email/phone or password you entered is incorrect. Please try again.');
      }
    } catch (e) {
      // Network or other error
      HapticFeedback.heavyImpact();
      _showErrorDialog('Connection Error',
          'Unable to connect to the server. Please check your internet connection and try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleSocialLogin(String provider) async {
    setState(() => _isLoading = true);

    try {
      // Simulate social login process
      await Future.delayed(const Duration(seconds: 3));

      // Mock social login success
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_logged_in_before', true);
      await prefs.setString('user_type', 'recipient'); //  'recipient' হিসাবে সেট করা হয়েছে
      await prefs.setString('user_name', 'Social User');

      HapticFeedback.lightImpact();

      Fluttertoast.showToast(
        msg: 'Logged in with $provider successfully!',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.getSuccessColor(true),
        textColor: Colors.white,
      );

      // নেভিগেশন এখন recipient-dashboard-এ যাবে
      Navigator.pushReplacementNamed(context, '/recipient-dashboard');
    } catch (e) {
      HapticFeedback.heavyImpact();
      _showErrorDialog('Social Login Failed',
          'Unable to login with $provider. Please try again or use email/password.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleBiometricLogin() async {
    setState(() => _isLoading = true);

    try {
      // Simulate biometric authentication
      await Future.delayed(const Duration(seconds: 2));

      // Mock biometric success
      final prefs = await SharedPreferences.getInstance();
      final userName = prefs.getString('user_name') ?? 'User';
      final userType = prefs.getString('user_type') ?? 'donor';

      HapticFeedback.lightImpact();

      Fluttertoast.showToast(
        msg: 'Biometric login successful!',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.getSuccessColor(true),
        textColor: Colors.white,
      );

      if (userType == 'donor') {
        Navigator.pushReplacementNamed(context, '/donor-dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/recipient-dashboard');
      }
    } catch (e) {
      HapticFeedback.heavyImpact();
      _showErrorDialog('Biometric Authentication Failed',
          'Unable to authenticate using biometrics. Please use email/password to login.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleForgotPassword() {
    Navigator.pushNamed(context, '/forgot-password');
  }

  void _handleRegister() {
    Navigator.pushNamed(context, '/registration-type-selection');
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4.w),
          ),
          title: Row(
            children: [
              // CustomIconWidget এখানে ব্যবহার করা যেতে পারে যদি আপনার কাছে 'error' আইকন থাকে
              // অন্যথায়, একটি সাধারণ আইকন ব্যবহার করুন।
              Icon(Icons.error, color: AppTheme.lightTheme.colorScheme.error, size: 6.w),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.primaryColor,
      body: SafeArea(
        child: Stack(
          children: [
            // ব্যাকগ্রাউন্ড ছবি, ওভারলে এবং লোগো
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                height: 35.h, // ছবির উচ্চতা সামান্য কমানো হয়েছে
                width: 100.w,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // ব্লার ইফেক্ট
                      child: Image.asset(
                        'assets/images/Untitled design (2).png', // ব্যাকগ্রাউন্ড ইমেজের পাথ
                        fit: BoxFit.cover,
                      ),
                    ),
                    Container(
                      color: AppTheme.lightTheme.primaryColor.withOpacity(0.3), // হালকা লাল ওভারলে
                    ),
                    Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 1.h),
                        child: Image.asset(
                          'assets/images/file_0000000077146230bf74cbe73bd207a5-removebg-preview-1753371042069.png', // লোগো ইমেজের পাথ
                          height: 22.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // লগইন ফর্ম এবং অন্যান্য উপাদান সহ সাদা কার্ড
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 65.h, // কার্ডের উচ্চতা হেডারের সাথে সামঞ্জস্যপূর্ণ করা হয়েছে (100h - 35h = 65h)
                width: 100.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8.w)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Login',
                        style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.lightTheme.colorScheme.onSurface,
                          fontSize: 24.sp,
                        ),
                      ),
                      SizedBox(height: 4.h),

                      // ইমেইল/ফোন ইনপুট ফিল্ড
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Email or Phone',
                          hintStyle: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                        ),
                        style: AppTheme.lightTheme.textTheme.bodyLarge,
                      ),
                      SizedBox(height: 2.h),

                      // পাসওয়ার্ড ইনপুট ফিল্ড
                      TextField(
                        controller: _passwordController,
                        obscureText: !_passwordVisible,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          hintStyle: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.3),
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
                      SizedBox(height: 1.h),

                      // Forgot Password? লিংক
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _isLoading ? null : _handleForgotPassword,
                          child: Text(
                            'Forgot Password?',
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.lightTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        height: 7.h,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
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
                            'Login',
                            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),

                      // Sign In With Google Button
                      SizedBox(
                        width: double.infinity,
                        height: 7.h,
                        child: OutlinedButton.icon(
                          onPressed: _isLoading ? null : () => _handleSocialLogin('Google'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.lightTheme.colorScheme.onSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: AppTheme.getBorderColor(true)),
                            ),
                            elevation: 3,
                          ),
                          icon: Image.asset(
                            'assets/images/Google.png',
                            height: 3.h,
                          ),
                          label: Text(
                            'Sign In With Google',
                            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),

                      // Don't have an Account? Register
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Don\'t have an Account?',
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: _isLoading ? null : _handleRegister,
                            child: Text(
                              'Register',
                              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                                color: AppTheme.lightTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),

                      // Terms of Service and Privacy Policy
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Text.rich(
                          TextSpan(
                            text: 'By clicking you agree to our ',
                            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                            ),
                            children: [
                              TextSpan(
                                text: 'Terms of Service',
                                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.lightTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                // onTap: () => Navigator.pushNamed(context, '/terms-of-service'),
                              ),
                              TextSpan(
                                text: ' and ',
                                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.lightTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                // onTap: () => Navigator.pushNamed(context, '/privacy-policy'),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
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
    );
  }
}

// CurvedHeaderWidget এর জন্য সম্ভাব্য কোড
// এই কোডটি আপনার 'widgets/curved_header_widget.dart' ফাইলে থাকতে হবে।
// LoginScreen এর জন্য CurvedHeaderWidget এর ব্যবহার ছবির সাথে সামঞ্জস্যপূর্ণ নয়,
// কারণ ছবিতে কোনো কার্ভড হেডার নেই। লোগো সরাসরি স্ক্রিনের উপরে আছে।
// তাই, এই উইজেটটি LoginScreen এ ব্যবহার করা হলেও, এর ডিজাইন ছবির সাথে মিলবে না।
// যদি আপনি CurvedHeaderWidget ব্যবহার করতে চান, তাহলে আপনাকে ছবির উপরের অংশটি কাস্টমাইজ করতে হবে।
// তবে, ছবির সাথে হুবহু মেলাতে হলে CurvedHeaderWidget এর ব্যবহার বাদ দিতে হবে।
// আমি এখানে CurvedHeaderWidget এর কোড রেখেছি কারণ এটি আপনার আগের কোডে ছিল।
class CurvedHeaderWidget extends StatelessWidget {
  final String title;
  final String subtitle;

  const CurvedHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // ছবির মতো লাল ব্যাকগ্রাউন্ডের উপরের অংশ
      height: 35.h, // লোগো এবং টেক্সটের জন্য পর্যাপ্ত উচ্চতা
      width: 100.w,
      color: AppTheme.lightTheme.primaryColor, // ছবির মতো লাল ব্যাকগ্রাউন্ড
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // লোগো এখানে সরাসরি যোগ করা হয়নি, কারণ LoginScreen এর build মেথডে এটি Stack এর মাধ্যমে যোগ করা হয়েছে।
          // যদি CurvedHeaderWidget এর ভেতরে লোগো চান, তাহলে এখানে Image.asset যোগ করতে পারেন।
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 28.sp, // রেসপনসিভ ফন্ট সাইজ
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            subtitle,
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16.sp, // রেসপনসিভ ফন্ট সাইজ
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
