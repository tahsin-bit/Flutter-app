import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Added for logout functionality
//import 'package:provider/provider.dart'; // Provider প্যাকেজ ইম্পোর্ট করা হয়েছে
import '../../core/app_export.dart'; // AppTheme এর জন্য
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import '../../providers/theme_provider.dart'; // ThemeProvider ইম্পোর্ট করা হয়েছে
import '../../providers/language_provider.dart'; // LanguageProvider ইম্পোর্ট করা হয়েছে

class RecipientSettingsPage extends StatefulWidget {
  const RecipientSettingsPage({Key? key}) : super(key: key);

  @override
  State<RecipientSettingsPage> createState() => _RecipientSettingsPageState();
}

class _RecipientSettingsPageState extends State<RecipientSettingsPage> {
  get Provider => null;

  @override
  Widget build(BuildContext context) {
    // ThemeProvider এবং LanguageProvider থেকে বর্তমান থিম ও ভাষা স্টেট অ্যাক্সেস করা হচ্ছে
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isLight = Theme.of(context).brightness == Brightness.light; // থিম লাইট কিনা তা চেক করা

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // থিম অনুযায়ী ব্যাকগ্রাউন্ড কালার
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center, // মাঝখানে অ্যালাইন করা
          children: [
            // কাস্টম হেডার সেকশন (অ্যাপ বার এর পরিবর্তে)
            Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 2.h), // স্ট্যাটাস বারের উচ্চতা যোগ করা হয়েছে
              child: SizedBox(
                width: double.infinity, // সম্পূর্ণ প্রস্থ
                child: Text(
                  'Settings',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary, // থিম অনুযায়ী প্রাইমারি কালার
                    fontWeight: FontWeight.w700,
                    fontSize: 24.sp,
                  ),
                  textAlign: TextAlign.center, // টেক্সট মাঝখানে অ্যালাইন করা
                ),
              ),
            ),
            SizedBox(height: 4.h), // হেডারের পর স্পেস
            _buildSettingsOption(
              'Theme',
              onTap: () => _showThemeSelectionDialog(themeProvider),
            ),
            _buildSettingsOption(
              'Language',
              onTap: () => _showLanguageSelectionDialog(languageProvider),
            ),
            _buildSettingsOption(
              'Terms of Service',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Navigating to Terms & Services')),
                );
                // Navigator.pushNamed(context, '/terms-of-service'); // আপনার রাউট যোগ করুন
              },
            ),
            _buildSettingsOption(
              'Privacy Policy',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Navigating to Privacy & Policy')),
                );
                // Navigator.pushNamed(context, '/privacy-policy'); // আপনার রাউট যোগ করুন
              },
            ),
            _buildSettingsOption(
              'Help & Support',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Navigating to Help & Support')),
                );
                // Navigator.pushNamed(context, '/help-support'); // আপনার রাউট যোগ করুন
              },
            ),
            _buildSettingsOption(
              'Password Reset',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Navigating to Password Reset')),
                );
                // Navigator.pushNamed(context, '/password-reset'); // আপনার রাউট যোগ করুন
              },
            ),
            SizedBox(height: 4.h),
            // App Version Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              decoration: AppTheme.cardDecoration(isLight: isLight), // AppTheme থেকে কার্ড ডেকোরেশন
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Version',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Divider(color: Theme.of(context).dividerColor.withOpacity(0.5)),
                  SizedBox(height: 1.h),
                  Text(
                    'Roktalap v2.0.0',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    'Roktalap is a platform that connects blood donors with recipients.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            // Logout Button
            Container(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _handleLogout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, // Red background for logout button
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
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

  Widget _buildSettingsOption(
      String title, {
        VoidCallback? onTap,
      }) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: AppTheme.cardDecoration(isLight: isLight), // AppTheme থেকে কার্ড ডেকোরেশন
      child: ListTile(
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: CustomIconWidget(
          iconName: 'chevron_right',
          color: Theme.of(context).colorScheme.onSurfaceVariant, // থিম অনুযায়ী কালার
          size: 20,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showThemeSelectionDialog(ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Select Theme'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text('System'),
                value: 'System',
                groupValue: themeProvider.themeMode == ThemeMode.system ? 'System' : null,
                onChanged: (value) {
                  themeProvider.setThemeMode(ThemeMode.system);
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: Text('Light'),
                value: 'Light',
                groupValue: themeProvider.themeMode == ThemeMode.light ? 'Light' : null,
                onChanged: (value) {
                  themeProvider.setThemeMode(ThemeMode.light);
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: Text('Dark'),
                value: 'Dark',
                groupValue: themeProvider.themeMode == ThemeMode.dark ? 'Dark' : null,
                onChanged: (value) {
                  themeProvider.setThemeMode(ThemeMode.dark);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguageSelectionDialog(LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Select Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text('Bangla'),
                value: 'bn', // Locale code for Bangla
                groupValue: languageProvider.locale.languageCode == 'bn' ? 'bn' : null,
                onChanged: (value) {
                  languageProvider.setLocale(const Locale('bn'));
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: Text('English'),
                value: 'en', // Locale code for English
                groupValue: languageProvider.locale.languageCode == 'en' ? 'en' : null,
                onChanged: (value) {
                  languageProvider.setLocale(const Locale('en'));
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: Text('Chakma'),
                value: 'ccp', // Example locale code for Chakma (might need adjustment based on actual locale)
                groupValue: languageProvider.locale.languageCode == 'ccp' ? 'ccp' : null,
                onChanged: (value) {
                  languageProvider.setLocale(const Locale('ccp'));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Handle logout functionality
  void _handleLogout() {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Clear user session from SharedPreferences
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear(); // Clear all preferences

              // Navigate to login screen and remove all previous routes
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login-screen',
                    (route) => false,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }
}