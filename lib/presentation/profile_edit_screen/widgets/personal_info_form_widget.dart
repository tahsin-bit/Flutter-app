import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class PersonalInfoFormWidget extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController addressController;
  final TextEditingController bioController;
  final TextEditingController birthdayController;
  final String? selectedBloodGroup;
  final String? currentAccountType;
  final DateTime? selectedBirthday;
  final Map<String, String?> fieldErrors;
  final FocusNode nameFocus;
  final FocusNode phoneFocus;
  final FocusNode emailFocus;
  final FocusNode addressFocus;
  final FocusNode bioFocus;
  final Function(DateTime) onBirthdaySelected;

  const PersonalInfoFormWidget({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.addressController,
    required this.bioController,
    required this.birthdayController,
    this.selectedBloodGroup,
    this.currentAccountType,
    this.selectedBirthday,
    required this.fieldErrors,
    required this.nameFocus,
    required this.phoneFocus,
    required this.emailFocus,
    required this.addressFocus,
    required this.bioFocus,
    required this.onBirthdaySelected,
  });

  Future<void> _selectBirthday(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedBirthday ?? DateTime(1990),
      firstDate: DateTime(1940),
      lastDate: DateTime.now()
          .subtract(Duration(days: 365 * 16)), // At least 16 years old
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Theme.of(context).colorScheme.primary,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onBirthdaySelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Text(
          'Personal Information',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        SizedBox(height: 3.h),

        // Full Name Field
        _buildFormField(
          context: context,
          label: 'Full Name *',
          controller: nameController,
          focusNode: nameFocus,
          nextFocusNode: phoneFocus,
          errorText: fieldErrors['name'],
          prefixIcon: 'person',
          textInputAction: TextInputAction.next,
          hint: 'Enter your full name',
        ),

        SizedBox(height: 3.h),

        // Phone Number Field
        _buildFormField(
          context: context,
          label: 'Phone Number *',
          controller: phoneController,
          focusNode: phoneFocus,
          nextFocusNode: emailFocus,
          errorText: fieldErrors['phone'],
          prefixIcon: 'phone',
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          hint: '01XXXXXXXXX',
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
        ),

        SizedBox(height: 3.h),

        // Email Field
        _buildFormField(
          context: context,
          label: 'Email Address *',
          controller: emailController,
          focusNode: emailFocus,
          nextFocusNode: addressFocus,
          errorText: fieldErrors['email'],
          prefixIcon: 'email',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          hint: 'Enter your email address',
        ),

        SizedBox(height: 3.h),

        // Blood Group Display (Read-only with verification badge)
        Text(
          'Blood Group',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        SizedBox(height: 1.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: 'bloodtype',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 3.w),
              Text(
                selectedBloodGroup ?? 'Not specified',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              Spacer(),
              CustomIconWidget(
                iconName: 'verified',
                color: Theme.of(context).colorScheme.tertiary,
                size: 20,
              ),
              SizedBox(width: 1.w),
              Text(
                'Verified',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.tertiary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),

        SizedBox(height: 3.h),

        // Birthday Field (for donors only)
        if (currentAccountType == 'donor') ...[
          Text(
            'Birthday',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          SizedBox(height: 1.h),
          GestureDetector(
            onTap: () => _selectBirthday(context),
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
                    iconName: 'cake',
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                    size: 20,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    birthdayController.text.isEmpty
                        ? 'Select your birthday'
                        : birthdayController.text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: birthdayController.text.isEmpty
                              ? Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6)
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  Spacer(),
                  CustomIconWidget(
                    iconName: 'calendar_today',
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 3.h),
        ],

        // Address Field
        _buildFormField(
          context: context,
          label: 'Address *',
          controller: addressController,
          focusNode: addressFocus,
          nextFocusNode: bioFocus,
          errorText: fieldErrors['address'],
          prefixIcon: 'location_on',
          textInputAction: TextInputAction.next,
          hint: 'Enter your complete address',
          maxLines: 2,
        ),

        SizedBox(height: 3.h),

        // Bio Field
        Text(
          'Bio',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: bioController,
          focusNode: bioFocus,
          maxLines: 4,
          maxLength: 500,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: 'Tell others about yourself...',
            errorText: fieldErrors['bio'],
            prefixIcon: Padding(
              padding: EdgeInsets.only(top: 3.w, left: 3.w, right: 3.w),
              child: CustomIconWidget(
                iconName: 'info',
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
                size: 20,
              ),
            ),
            counterStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: bioController.text.length > 450
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocusNode,
    String? errorText,
    required String prefixIcon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    required String hint,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          maxLines: maxLines,
          inputFormatters: inputFormatters,
          onFieldSubmitted: (_) {
            if (nextFocusNode != null) {
              nextFocusNode.requestFocus();
            }
          },
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: CustomIconWidget(
                iconName: prefixIcon,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
