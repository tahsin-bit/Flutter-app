import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart'; // Sizer প্যাকেজ ইম্পোর্ট করা হয়েছে
import 'package:supabase_flutter/supabase_flutter.dart';

// আপনার প্রোজেক্টের অন্যান্য প্রয়োজনীয় ইম্পোর্টস
// নিশ্চিত করুন যে এই পাথগুলো আপনার প্রোজেক্টের সাথে মিলে যায়।
import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../services/supabase_service.dart'; // SupabaseService এর জন্য
import './widgets/countdown_timer_widget.dart';
import './widgets/curved_header_widget.dart'; // CurvedHeaderWidget এর জন্য
import './widgets/email_input_widget.dart';
import './widgets/otp_input_widget.dart';
import './widgets/password_reset_form_widget.dart';
import '../../core/utils/custom_icon_widget.dart'; // CustomIconWidget এর জন্য

// ForgotPasswordScreen এর বিভিন্ন স্টেট Enum
enum ForgotPasswordState {
  emailInput,        // ইমেইল ইনপুট করার স্টেট
  otpVerification,   // OTP ভেরিফিকেশন করার স্টেট
  passwordReset,     // পাসওয়ার্ড রিসেট করার স্টেট
  success,           // সফলতার স্টেট
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController(); // ইমেইল ইনপুট কন্ট্রোলার
  ForgotPasswordState _currentState = ForgotPasswordState.emailInput; // বর্তমান স্টেট
  String? _emailError; // ইমেইল ভ্যালিডেশন এরর মেসেজ
  String? _otpError; // OTP ভ্যালিডেশন এরর মেসেজ
  bool _isLoading = false; // লোডিং স্টেট ট্র্যাক করার জন্য
  String _enteredOtp = ''; // OTP ইনপুটের জন্য (বর্তমানে সরাসরি ব্যবহৃত হচ্ছে না, কিন্তু ভবিষ্যতের জন্য রাখা)

  @override
  void dispose() {
    _emailController.dispose(); // কন্ট্রোলার ডিসপোজ করা হচ্ছে মেমরি লিক এড়াতে
    super.dispose();
  }

  // ইমেইল ঠিকানা বৈধ কিনা তা পরীক্ষা করার জন্য রেগুলার এক্সপ্রেশন
  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  // ইমেইল ইনপুট ফিল্ড ভ্যালিডেট করার ফাংশন
  void _validateEmail() {
    setState(() {
      _emailError = null; // প্রতিবার ভ্যালিডেশনের আগে এরর রিসেট করা হয়

      if (_emailController.text.isEmpty) {
        _emailError = 'Email address is required';
      } else if (!_isValidEmail(_emailController.text)) {
        _emailError = 'Please enter a valid email address';
      }
    });
  }

  // Supabase ব্যবহার করে পাসওয়ার্ড রিসেট ইমেইল পাঠানোর ফাংশন
  Future<void> _sendOtp() async {
    _validateEmail(); // ইমেইল ভ্যালিডেট করা হচ্ছে
    if (_emailError != null) return; // যদি এরর থাকে, তাহলে আর এগোবে না

    setState(() {
      _isLoading = true; // লোডিং স্টেট অন করা হচ্ছে
    });

    try {
      await SupabaseService.client.auth.resetPasswordForEmail(
        _emailController.text,
        redirectTo: 'com.roktalap.app://reset-password', // Supabase কলব্যাকের জন্য ডিপ লিংক
      );

      setState(() {
        _isLoading = false; // লোডিং স্টেট অফ করা হচ্ছে
        _currentState = ForgotPasswordState.otpVerification; // স্টেট পরিবর্তন
      });

      // সফলতার মেসেজ দেখানো হচ্ছে
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification code sent to ${_emailController.text}'),
            backgroundColor: AppTheme.getSuccessColor(true),
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      // ত্রুটি হলে এরর মেসেজ দেখানো হচ্ছে
      setState(() {
        _isLoading = false;
        _emailError = 'Email address not found in our records'; // সাধারণ এরর মেসেজ
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send verification code'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  // OTP ভেরিফাই করার ফাংশন
  Future<void> _verifyOtp(String otp) async {
    setState(() {
      _isLoading = true; // লোডিং স্টেট অন
      _otpError = null; // এরর রিসেট
    });

    // এখানে আপনার আসল OTP ভেরিফিকেশন লজিক যাবে (যেমন Supabase অথ কল)
    // বর্তমানে, এটি একটি মক কল এবং "123456" OTP হিসেবে গ্রহণ করা হচ্ছে।
    await Future.delayed(Duration(seconds: 1)); // API কল সিমুলেশন

    if (otp == "123456") { // মক ভেরিফিকেশন
      setState(() {
        _isLoading = false;
        _currentState = ForgotPasswordState.passwordReset; // স্টেট পরিবর্তন
      });
    } else {
      setState(() {
        _isLoading = false;
        _otpError = 'Invalid verification code. Please try again.'; // এরর মেসেজ
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid verification code'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  // OTP পুনরায় পাঠানোর ফাংশন
  Future<void> _resendOtp() async {
    setState(() {
      _isLoading = true; // লোডিং স্টেট অন
    });

    try {
      // Supabase ব্যবহার করে পুনরায় ইমেইল পাঠানো হচ্ছে
      await SupabaseService.client.auth.resetPasswordForEmail(
        _emailController.text,
        redirectTo: 'com.roktalap.app://reset-password',
      );

      setState(() {
        _isLoading = false; // লোডিং স্টেট অফ
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
            Text('New verification code sent to ${_emailController.text}'),
            backgroundColor: AppTheme.getSuccessColor(true),
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      // ত্রুটি হলে এরর মেসেজ
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend verification code'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  // নতুন পাসওয়ার্ড সেট করার ফাংশন
  Future<void> _resetPassword(
      String newPassword, String confirmPassword) async {
    setState(() {
      _isLoading = true; // লোডিং স্টেট অন
    });

    try {
      // Supabase ব্যবহার করে ব্যবহারকারীর পাসওয়ার্ড আপডেট করা হচ্ছে
      // এখানে SupabaseAuthClient.updateUser() একটি UserAttributes অবজেক্ট আশা করে
      await SupabaseService.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      setState(() {
        _isLoading = false; // লোডিং স্টেট অফ
        _currentState = ForgotPasswordState.success; // স্টেট পরিবর্তন
      });
    } catch (e) {
      // ত্রুটি হলে এরর মেসেজ
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reset password. Please try again.'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  // লগইন স্ক্রিনে ফিরে যাওয়ার ফাংশন
  void _returnToLogin() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login-screen', // লগইন স্ক্রিনের রাউট
          (route) => false, // আগের সব রুট পপ করে দেওয়া হচ্ছে
    );
  }

  // আগের স্টেটে ফিরে যাওয়ার ফাংশন
  void _goBack() {
    if (_currentState == ForgotPasswordState.otpVerification) {
      setState(() {
        _currentState = ForgotPasswordState.emailInput;
      });
    } else if (_currentState == ForgotPasswordState.passwordReset) {
      setState(() {
        _currentState = ForgotPasswordState.otpVerification;
      });
    } else {
      Navigator.pop(context); // যদি প্রথম স্টেটে থাকে, তাহলে আগের স্ক্রিনে (যেমন লগইন স্ক্রিন) ফিরে যাবে
    }
  }

  // বর্তমান স্টেট অনুযায়ী হেডারের টাইটেল সেট করে
  String _getHeaderTitle() {
    switch (_currentState) {
      case ForgotPasswordState.emailInput:
        return 'Forgot Password';
      case ForgotPasswordState.otpVerification:
        return 'Verify Code';
      case ForgotPasswordState.passwordReset:
        return 'Reset Password';
      case ForgotPasswordState.success:
        return 'Success';
    }
  }

  // বর্তমান স্টেট অনুযায়ী হেডারের সাবটাইটেল সেট করে
  String _getHeaderSubtitle() {
    switch (_currentState) {
      case ForgotPasswordState.emailInput:
        return 'Enter your email to receive a verification code';
      case ForgotPasswordState.otpVerification:
        return 'Enter the 6-digit code sent to your email';
      case ForgotPasswordState.passwordReset:
        return 'Create a new secure password for your account';
      case ForgotPasswordState.success:
        return 'Your password has been successfully updated';
    }
  }

  // বর্তমান স্টেট অনুযায়ী প্রধান কন্টেন্ট উইজেট বিল্ড করে
  Widget _buildContent() {
    switch (_currentState) {
      case ForgotPasswordState.emailInput:
        return _buildEmailInputContent();
      case ForgotPasswordState.otpVerification:
        return _buildOtpVerificationContent();
      case ForgotPasswordState.passwordReset:
        return _buildPasswordResetContent();
      case ForgotPasswordState.success:
        return _buildSuccessContent();
    }
  }

  // ইমেইল ইনপুট স্টেটের জন্য UI বিল্ড করে
  Widget _buildEmailInputContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EmailInputWidget(
          controller: _emailController,
          errorText: _emailError,
          onChanged: () {
            if (_emailError != null) {
              setState(() {
                _emailError = null; // ইনপুট পরিবর্তন হলে এরর মুছে ফেলা হয়
              });
            }
          },
        ),
        SizedBox(height: 4.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        SizedBox(
          width: double.infinity, // সম্পূর্ণ উপলব্ধ প্রস্থ নেবে
          height: 7.h, // রেসপনসিভ হাইট
          child: ElevatedButton(
            onPressed: _isLoading ? null : _sendOtp, // লোডিং অবস্থায় ক্লিক করা যাবে না
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? SizedBox(
              width: 5.w, // রেসপনসিভ প্রস্থ (সার্কেল প্রোগ্রেস ইন্ডিকেটরের জন্য)
              height: 5.w, // রেসপনসিভ হাইট
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : Text(
              'Send Verification Code',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: 3.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        Center(
          child: TextButton(
            onPressed: () => Navigator.pushNamed(context, '/login-screen'),
            child: Text(
              'Back to Login',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // OTP ভেরিফিকেশন স্টেটের জন্য UI বিল্ড করে
  Widget _buildOtpVerificationContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(4.w), // রেসপনসিভ প্যাডিং
          decoration: BoxDecoration(
            // .withValues এর পরিবর্তে .withOpacity ব্যবহার করা হয়েছে
            color: AppTheme.lightTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: 'email',
                color: AppTheme.lightTheme.primaryColor,
                size: 5.w, // রেসপনসিভ আইকন সাইজ
              ),
              SizedBox(width: 3.w), // রেসপনসিভ হরাইজন্টাল স্পেস
              Expanded(
                child: Text(
                  'Code sent to ${_emailController.text}',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        OtpInputWidget(
          onCompleted: _verifyOtp, // OTP ইনপুট সম্পন্ন হলে এই ফাংশন কল হবে
          onChanged: () {
            if (_otpError != null) {
              setState(() {
                _otpError = null; // ইনপুট পরিবর্তন হলে এরর মুছে ফেলা হয়
              });
            }
          },
        ),
        if (_otpError != null) ...[
          SizedBox(height: 2.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
          Container(
            padding: EdgeInsets.all(3.w), // রেসপনসিভ প্যাডিং
            decoration: BoxDecoration(
              // .withValues এর পরিবর্তে .withOpacity ব্যবহার করা হয়েছে
              color: AppTheme.lightTheme.colorScheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'error',
                  color: AppTheme.lightTheme.colorScheme.error,
                  size: 4.w, // রেসপনসিভ আইকন সাইজ
                ),
                SizedBox(width: 2.w), // রেসপনসিভ হরাইজন্টাল স্পেস
                Expanded(
                  child: Text(
                    _otpError!,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: 4.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        CountdownTimerWidget(
          initialSeconds: 60,
          onResendEnabled: () {
            // যখন রিসেন্ড বাটন এনেবল হবে, তখন কিছু করার দরকার হলে এখানে লজিক যোগ করুন
          },
          onResendPressed: _resendOtp, // রিসেন্ড বাটনে চাপলে OTP পুনরায় পাঠানো হবে
        ),
        SizedBox(height: 4.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _goBack, // "Back" বাটনে চাপলে আগের স্টেটে ফিরে যাবে
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h), // রেসপনসিভ প্যাডিং
                  side: BorderSide(
                    color: AppTheme.getBorderColor(true),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Back',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // পাসওয়ার্ড রিসেট স্টেটের জন্য UI বিল্ড করে
  Widget _buildPasswordResetContent() {
    return Column(
      children: [
        PasswordResetFormWidget(
          onPasswordReset: _resetPassword, // পাসওয়ার্ড রিসেট হলে এই ফাংশন কল হবে
        ),
        SizedBox(height: 3.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        OutlinedButton(
          onPressed: _goBack, // "Back to Verification" বাটনে চাপলে আগের স্টেটে ফিরে যাবে
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 8.w), // রেসপনসিভ প্যাডিং
            side: BorderSide(
              color: AppTheme.getBorderColor(true),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Back to Verification',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // সফলতার স্টেটের জন্য UI বিল্ড করে
  Widget _buildSuccessContent() {
    return Column(
      children: [
        SizedBox(height: 4.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        Container(
          width: 20.w, // রেসপনসিভ প্রস্থ
          height: 20.w, // রেসপনসিভ হাইট (বৃত্তাকার আইকনের জন্য প্রস্থের সমান রাখা হয়েছে)
          decoration: BoxDecoration(
            color: AppTheme.getSuccessColor(true),
            shape: BoxShape.circle,
          ),
          child: CustomIconWidget(
            iconName: 'check',
            color: Colors.white,
            size: 10.w, // রেসপনসিভ আইকন সাইজ
          ),
        ),
        SizedBox(height: 4.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        Text(
          'Password Updated Successfully!',
          style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 2.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        Text(
          'Your password has been updated successfully. You can now log in with your new password.',
          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 6.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
        SizedBox(
          width: double.infinity, // সম্পূর্ণ উপলব্ধ প্রস্থ নেবে
          height: 7.h, // রেসপনসিভ হাইট
          child: ElevatedButton(
            onPressed: _returnToLogin, // "Back to Login" বাটনে চাপলে লগইন স্ক্রিনে ফিরে যাবে
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Back to Login',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              // CurvedHeaderWidget: নিশ্চিত করুন যে এই উইজেটটিও তার ভেতরের লেআউট রেসপনসিভভাবে তৈরি করছে।
              CurvedHeaderWidget(
                title: _getHeaderTitle(),
                subtitle: _getHeaderSubtitle(),
              ),
              Expanded( // বাকি স্ক্রিন এরিয়াটি Expanded ব্যবহার করে পূরণ করা হচ্ছে
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h), // রেসপনসিভ প্যাডিং
                  child: _buildContent(), // বর্তমান স্টেটের কন্টেন্ট
                ),
              ),
            ],
          ),
          // লোডিং ওভারলে: _isLoading true হলে এটি স্ক্রিন জুড়ে একটি প্রোগ্রেস ইন্ডিকেটর দেখাবে।
          if (_isLoading)
            Container(
              // .withValues এর পরিবর্তে .withOpacity ব্যবহার করা হয়েছে
              color: Colors.black.withOpacity(0.3), // সেমি-ট্রান্সপারেন্ট ব্যাকগ্রাউন্ড
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(6.w), // রেসপনসিভ প্যাডিং
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // কন্টেন্ট অনুযায়ী আকার নেবে
                    children: [
                      CircularProgressIndicator(
                        color: AppTheme.lightTheme.primaryColor,
                      ),
                      SizedBox(height: 2.h), // রেসপনসিভ ভার্টিক্যাল স্পেস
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
    );
  }
}

// CurvedHeaderWidget এর জন্য সম্ভাব্য কোড
// এই কোডটি আপনার 'widgets/curved_header_widget.dart' ফাইলে থাকতে হবে।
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
    return Stack(
      children: [
        // এখানে আপনার কার্ভড ব্যাকগ্রাউন্ড ড্রইং এর কোড থাকবে।
        // এটি সাধারণত একটি CustomPaint বা Container যার একটি নির্দিষ্ট আকার এবং ডেকোরেশন থাকে।
        // উদাহরণস্বরূপ, একটি সাধারণ কালারড কন্টেইনার:
        Container(
          height: 30.h, // রেসপনসিভ হাইট
          width: 100.w, // সম্পূর্ণ প্রস্থ
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor, // আপনার থিম থেকে কালার
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.w)), // রেসপনসিভ বর্ডার রেডিয়াস
          ),
          alignment: Alignment.center, // কন্টেন্ট মাঝখানে রাখার জন্য
        ),
        Padding(
          padding: EdgeInsets.only(top: 8.h, left: 6.w, right: 6.w, bottom: 2.h), // রেসপনসিভ প্যাডিং
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 24.sp, // রেসপনসিভ ফন্ট সাইজ
                ),
              ),
              SizedBox(height: 1.h), // রেসপনসিভ স্পেস
              // এখানে ওভারফ্লো সমস্যা সমাধানের জন্য Expanded ব্যবহার করা হয়েছে
              // এটি নিশ্চিত করবে যে সাবটাইটেল টেক্সট তার উপলব্ধ স্থান নেবে
              SizedBox(
                width: 100.w - (6.w * 2), // স্ক্রিনের প্রস্থ থেকে প্যাডিং বাদ দিয়ে
                child: Text(
                  subtitle,
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14.sp, // রেসপনসিভ ফন্ট সাইজ
                  ),
                  // টেক্সট যদি বেশি লম্বা হয়, তাহলে স্বয়ংক্রিয়ভাবে নতুন লাইনে যাবে
                  softWrap: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
