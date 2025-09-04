import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'dart:ui'; // ImageFilter ব্যবহারের জন্য

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/account_type_card.dart';
import './widgets/benefits_list_widget.dart';
import './widgets/curved_header_container.dart';
import './widgets/login_link_widget.dart';

class RegistrationTypeSelection extends StatefulWidget {
  const RegistrationTypeSelection({super.key});

  @override
  State<RegistrationTypeSelection> createState() =>
      _RegistrationTypeSelectionState();
}

class _RegistrationTypeSelectionState extends State<RegistrationTypeSelection>
    with TickerProviderStateMixin {
  String? selectedAccountType;
  bool isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Mock data for account types
  final List<Map<String, dynamic>> accountTypes = [
    {
      "id": "donor",
      "title": "Blood Donor",
      "subtitle": "Help Save Lives",
      "description":
      "Join our community of life-savers. Donate blood regularly and help those in emergency situations within your area.",
      "iconName": "favorite",
      "benefits": [
        "Get notified of emergency blood requests nearby",
        "Track your donation history and certificates",
        "Connect with recipients and make a difference",
        "Receive health checkups and donation reminders"
      ]
    },
    {
      "id": "recipient",
      "title": "Blood Recipient",
      "subtitle": "Find Life-Saving Help",
      "description":
      "Find blood donors quickly during emergencies. Connect with verified donors in your area within minutes.",
      "iconName": "healing",
      "benefits": [
        "Find donors within 20km radius instantly",
        "Send emergency requests to matching blood groups",
        "Chat directly with available donors",
        "Access verified donor profiles and reviews"
      ]
    }
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadSavedAccountType();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  Future<void> _loadSavedAccountType() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedType = prefs.getString('selected_account_type');
      if (savedType != null && mounted) {
        setState(() {
          selectedAccountType = savedType;
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _saveAccountType(String accountType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_account_type', accountType);
    } catch (e) {
      // Handle error silently
    }
  }

  void _selectAccountType(String accountType) {
    HapticFeedback.mediumImpact();
    setState(() {
      selectedAccountType = accountType;
    });
    _saveAccountType(accountType);
  }

  void _navigateToRegistration() {
    if (selectedAccountType == null) return;

    setState(() {
      isLoading = true;
    });

    // Navigate after a brief delay to show loading state
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        final route = selectedAccountType == 'donor'
            ? '/donor-registration'
            : '/recipient-registration';

        Navigator.pushNamed(context, route);
      }
    });
  }

  void _navigateToLogin() {
    Navigator.pushNamed(context, '/login-screen');
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Stack(
            children: [
              // আপডেট করা হেডার অংশ
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: screenHeight * 0.35,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // ব্লার ইফেক্ট
                      child: Image.asset(
                        'assets/images/Untitled design (2).png', // ব্যাকগ্রাউন্ড ইমেজের পাথ
                        fit: BoxFit.cover, // পুরো কন্টেইনার জুড়ে ফিট হবে
                      ),
                    ),
                    Container(
                      color: AppTheme.lightTheme.primaryColor.withOpacity(0.3), // হালকা লাল ওভারলে
                    ),
                    Center(
                      child: SizedBox(
                        height: screenHeight * 0.22,
                        child: Image.asset(
                          'assets/images/file_0000000077146230bf74cbe73bd207a5-removebg-preview-1753371042069.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: screenHeight * 0.30,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8.w),
                      topRight: Radius.circular(8.w),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        SizedBox(height: 3.h),
                        Text(
                          'Create Account',
                          style: AppTheme.lightTheme.textTheme.headlineMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Choose your account type to get started',
                          style: AppTheme.lightTheme.textTheme.bodyLarge
                              ?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 3.h),
                        ...accountTypes
                            .map((accountType) => _buildAccountCard(
                          title: accountType['title'] as String,
                          subtitle: accountType['subtitle'] as String,
                          description:
                          accountType['description'] as String,
                          iconName: accountType['iconName'] as String,
                          id: accountType['id'] as String,
                        ))
                            .toList(),
                        SizedBox(height: 3.h),
                        if (selectedAccountType != null)
                          SizedBox(
                            width: double.infinity,
                            height: 6.h,
                            child: ElevatedButton(
                              onPressed:
                              isLoading ? null : _navigateToRegistration,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                AppTheme.lightTheme.colorScheme.primary,
                                foregroundColor:
                                AppTheme.lightTheme.colorScheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: isLoading
                                  ? SizedBox(
                                width: 5.w,
                                height: 5.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                  AlwaysStoppedAnimation<Color>(
                                    AppTheme
                                        .lightTheme.colorScheme.onPrimary,
                                  ),
                                ),
                              )
                                  : Text(
                                'Continue',
                                style: AppTheme
                                    .lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                  color: AppTheme
                                      .lightTheme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        SizedBox(height: 4.h),
                        LoginLinkWidget(
                          onTap: _navigateToLogin,
                        ),
                        SizedBox(height: 4.h),
                        _buildTermsAndPrivacy(),
                        SizedBox(height: 2.h),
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

  Widget _buildTermsAndPrivacy() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          Text(
            'By clicking you agree to our ',
            style: AppTheme.lightTheme.textTheme.bodySmall
                ?.copyWith(
              color:
              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          GestureDetector(
            onTap: () {
              // TODO: Implement navigation to Terms of Service
            },
            child: Text(
              'Terms of Service',
              style: AppTheme.lightTheme.textTheme.bodySmall
                  ?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          Text(
            ' and ',
            style: AppTheme.lightTheme.textTheme.bodySmall
                ?.copyWith(
              color:
              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          GestureDetector(
            onTap: () {
              // TODO: Implement navigation to Privacy Policy
            },
            child: Text(
              'Privacy Policy',
              style: AppTheme.lightTheme.textTheme.bodySmall
                  ?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard({
    required String title,
    required String subtitle,
    required String description,
    required String iconName,
    required String id,
  }) {
    bool isSelected = selectedAccountType == id;
    return GestureDetector(
      onTap: () => _selectAccountType(id),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 1.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary.withOpacity(0.05)
              : AppTheme.lightTheme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                .withOpacity(0.2),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                  .withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    iconName == 'favorite' ? Icons.favorite : Icons.healing,
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.onPrimary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 6.w,
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.lightTheme.colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        subtitle,
                        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              description,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? Icons.check_circle_outline : Icons.circle_outlined,
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.onPrimary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Tap to select',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.onPrimary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// আপনার কোডের অন্যান্য উইজেট
class CurvedHeaderContainer extends StatelessWidget {
  final String title;
  final String subtitle;

  const CurvedHeaderContainer({Key? key, required this.title, required this.subtitle}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(); // এই উইজেটটি এখন আর ব্যবহৃত হচ্ছে না
  }
}

class LoginLinkWidget extends StatelessWidget {
  final VoidCallback onTap;

  const LoginLinkWidget({Key? key, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Already have an account? ',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            TextSpan(
              text: 'Login',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// BenefitsListWidget এবং AppTheme, AppColors, Sizer, Shared_Preferences সম্পর্কিত কোড এখানে অন্তর্ভুক্ত করা হয়নি, কারণ সেগুলোর প্রয়োজন নেই।
