import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class TermsPrivacyWidget extends StatelessWidget {
  final bool isAccepted;
  final Function(bool) onChanged;

  const TermsPrivacyWidget({
    super.key,
    required this.isAccepted,
    required this.onChanged,
  });

  void _showTermsOfService(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 80.h,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Terms of Service',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: CustomIconWidget(
                      iconName: 'close',
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  _getTermsOfServiceText(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 80.h,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Privacy Policy',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: CustomIconWidget(
                      iconName: 'close',
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  _getPrivacyPolicyText(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTermsOfServiceText() {
    return '''
ROKTALAP TERMS OF SERVICE

Last updated: July 20, 2025

1. ACCEPTANCE OF TERMS
By using Roktalap, you agree to these Terms of Service. If you disagree with any part of these terms, you may not use our service.

2. DESCRIPTION OF SERVICE
Roktalap is a blood donation management platform that connects voluntary blood donors with recipients in need of blood donations through location-based matching.

3. USER RESPONSIBILITIES
- Provide accurate and truthful information
- Maintain confidentiality of your account credentials
- Use the service only for legitimate blood donation purposes
- Comply with all applicable laws and regulations

4. DONOR OBLIGATIONS
- Must be medically eligible to donate blood
- Provide accurate health and contact information
- Respond promptly to emergency blood requests when possible
- Follow proper medical protocols for blood donation

5. RECIPIENT OBLIGATIONS
- Use the service only for genuine medical emergencies
- Provide accurate information about blood requirements
- Respect donor privacy and availability
- Follow up appropriately with donors who respond

6. PRIVACY AND DATA PROTECTION
Your privacy is important to us. Please review our Privacy Policy to understand how we collect, use, and protect your information.

7. PROHIBITED USES
- Commercial use of donor information
- Harassment of other users
- False emergency requests
- Sharing of personal information without consent

8. LIMITATION OF LIABILITY
Roktalap serves as a platform to connect donors and recipients. We are not responsible for medical decisions, blood quality, or medical outcomes.

9. TERMINATION
We reserve the right to terminate accounts that violate these terms or engage in inappropriate behavior.

10. CHANGES TO TERMS
We may update these terms periodically. Continued use of the service constitutes acceptance of updated terms.

For questions about these terms, contact us at support@roktalap.com
    ''';
  }

  String _getPrivacyPolicyText() {
    return '''
ROKTALAP PRIVACY POLICY

Last updated: July 20, 2025

1. INFORMATION WE COLLECT
We collect information you provide directly to us, such as:
- Personal information (name, email, phone number)
- Health information (blood group, donation history)
- Location data (for matching purposes)
- Profile information and preferences

2. HOW WE USE YOUR INFORMATION
- Connect donors with recipients in need
- Send notifications about blood requests
- Improve our services and user experience
- Ensure platform safety and security
- Comply with legal obligations

3. INFORMATION SHARING
We do not sell your personal information. We may share information:
- With other users for donation matching
- With healthcare providers when necessary
- With law enforcement if required by law
- With service providers who assist our operations

4. LOCATION DATA
We use your location to:
- Match you with nearby donors/recipients
- Show relevant blood requests in your area
- Improve service accuracy and response times

You can control location sharing through your device settings.

5. DATA SECURITY
We implement appropriate security measures to protect your information:
- Encryption of sensitive data
- Secure data transmission
- Regular security audits
- Access controls and authentication

6. YOUR RIGHTS
You have the right to:
- Access your personal information
- Correct inaccurate information
- Delete your account and data
- Control how your information is used
- Withdraw consent for data processing

7. DATA RETENTION
We retain your information as long as your account is active or as needed to provide services. You may request deletion at any time.

8. CHILDREN'S PRIVACY
Our service is not intended for users under 18 years of age. We do not knowingly collect information from children.

9. INTERNATIONAL TRANSFERS
Your information may be transferred to and processed in countries other than your own, with appropriate safeguards in place.

10. CHANGES TO PRIVACY POLICY
We may update this policy periodically. We will notify you of significant changes through the app or email.

11. CONTACT US
For privacy-related questions or requests, contact us at:
Email: privacy@roktalap.com
Phone: +880-1234-567890

This policy is governed by the laws of Bangladesh.
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: isAccepted,
          onChanged: (value) => onChanged(value ?? false),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 1.5.h),
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                children: [
                  TextSpan(text: 'I agree to the '),
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => _showTermsOfService(context),
                      child: Text(
                        'Terms of Service',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.underline,
                            ),
                      ),
                    ),
                  ),
                  TextSpan(text: ' and '),
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => _showPrivacyPolicy(context),
                      child: Text(
                        'Privacy Policy',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.underline,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
