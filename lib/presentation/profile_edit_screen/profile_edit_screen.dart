import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/profile_photo_section_widget.dart';
import './widgets/personal_info_form_widget.dart';
import './widgets/location_update_section_widget.dart';
import './widgets/emergency_contacts_widget.dart';
import './widgets/account_type_switch_widget.dart';
import './widgets/save_changes_button_widget.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  // Profile data controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _bioController = TextEditingController();
  final _birthdayController = TextEditingController();

  // Current profile data
  String? _profileImagePath;
  String? _selectedBloodGroup;
  String? _currentAccountType;
  DateTime? _selectedBirthday;
  String? _currentLocation;
  List<String> _emergencyContacts = [''];

  // Form states
  bool _hasChanges = false;
  bool _isLoading = false;
  Map<String, String?> _fieldErrors = {};

  // Focus nodes
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _addressFocus = FocusNode();
  final _bioFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _setupTextListeners();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    _birthdayController.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _addressFocus.dispose();
    _bioFocus.dispose();
    super.dispose();
  }

  void _setupTextListeners() {
    _nameController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _addressController.addListener(_onFieldChanged);
    _bioController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
    _saveDraftData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);

    try {
      // Simulate loading profile data from Supabase
      await Future.delayed(Duration(seconds: 1));

      // Mock profile data - in real app, load from Supabase
      final profileData = {
        'name': 'Mohammad Rahman',
        'phone': '01712345678',
        'email': 'mohammad.rahman@example.com',
        'address': 'Dhaka, Bangladesh',
        'bio':
            'Regular blood donor committed to saving lives in our community.',
        'blood_group': 'B+',
        'account_type': 'donor',
        'birthday': '1990-05-15',
        'location': 'Gulshan, Dhaka',
        'emergency_contacts': ['01798765432', '01634567890'],
      };

      _nameController.text = (profileData['name'] as String?) ?? '';
      _phoneController.text = (profileData['phone'] as String?) ?? '';
      _emailController.text = (profileData['email'] as String?) ?? '';
      _addressController.text = (profileData['address'] as String?) ?? '';
      _bioController.text = (profileData['bio'] as String?) ?? '';
      _selectedBloodGroup = profileData['blood_group'] as String?;
      _currentAccountType = profileData['account_type'] as String?;
      _currentLocation = profileData['location'] as String?;
      _emergencyContacts =
          List<String>.from((profileData['emergency_contacts'] as List?) ?? ['']);

      // Parse birthday
      if (profileData['birthday'] != null) {
        _selectedBirthday = DateTime.tryParse(profileData['birthday'] as String);
        _birthdayController.text = _selectedBirthday != null
            ? '${_selectedBirthday!.day}/${_selectedBirthday!.month}/${_selectedBirthday!.year}'
            : '';
      }
    } catch (e) {
      _showErrorSnackBar('Failed to load profile data');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _saveDraftData() {
    // Auto-save draft data to prevent loss during interruptions
    // In real app, save to local storage or Supabase drafts table
  }

  bool _validateForm() {
    _fieldErrors.clear();
    bool isValid = true;

    // Validate name
    if (_nameController.text.trim().isEmpty) {
      _fieldErrors['name'] = 'Full name is required';
      isValid = false;
    } else if (_nameController.text.trim().length < 2) {
      _fieldErrors['name'] = 'Name must be at least 2 characters';
      isValid = false;
    }

    // Validate phone
    if (_phoneController.text.trim().isEmpty) {
      _fieldErrors['phone'] = 'Phone number is required';
      isValid = false;
    } else if (!RegExp(r'^(\+880|880|0)?1[3-9]\d{8}$')
        .hasMatch(_phoneController.text)) {
      _fieldErrors['phone'] = 'Enter a valid Bangladesh mobile number';
      isValid = false;
    }

    // Validate email
    if (_emailController.text.trim().isEmpty) {
      _fieldErrors['email'] = 'Email address is required';
      isValid = false;
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(_emailController.text)) {
      _fieldErrors['email'] = 'Enter a valid email address';
      isValid = false;
    }

    // Validate address
    if (_addressController.text.trim().isEmpty) {
      _fieldErrors['address'] = 'Address is required';
      isValid = false;
    }

    // Validate bio character limit
    if (_bioController.text.length > 500) {
      _fieldErrors['bio'] = 'Bio must be less than 500 characters';
      isValid = false;
    }

    setState(() {});
    return isValid;
  }

  Future<void> _saveProfile() async {
    if (!_validateForm()) {
      _showErrorSnackBar('Please fix the errors below');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Simulate saving to Supabase
      await Future.delayed(Duration(seconds: 2));

      final updatedProfile = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'address': _addressController.text.trim(),
        'bio': _bioController.text.trim(),
        'blood_group': _selectedBloodGroup,
        'account_type': _currentAccountType,
        'birthday': _selectedBirthday?.toIso8601String(),
        'location': _currentLocation,
        'emergency_contacts':
            _emergencyContacts.where((c) => c.isNotEmpty).toList(),
        'profile_image': _profileImagePath,
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Show success feedback with haptic
      HapticFeedback.lightImpact();
      _showSuccessSnackBar('Profile updated successfully');

      setState(() => _hasChanges = false);

      // Navigate back after short delay
      await Future.delayed(Duration(milliseconds: 1500));
      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar('Failed to save profile changes');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: Theme.of(context).colorScheme.tertiary,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(message),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'error',
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(message),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Unsaved Changes'),
            content: Text(
                'You have unsaved changes. Are you sure you want to go back?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  'Discard',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text('Edit Profile'),
          leading: IconButton(
            onPressed: () async {
              if (await _onWillPop()) {
                Navigator.pop(context);
              }
            },
            icon: CustomIconWidget(
              iconName: 'arrow_back',
              color: Theme.of(context).colorScheme.onSurface,
              size: 24,
            ),
          ),
          actions: [
            if (_hasChanges)
              TextButton(
                onPressed: _isLoading ? null : _saveProfile,
                child: Text(
                  'Save',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        body: _isLoading && _nameController.text.isEmpty
            ? Center(
                child: CircularProgressIndicator(),
              )
            : SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 2.h),

                      // Profile Photo Section
                      ProfilePhotoSectionWidget(
                        currentImagePath: _profileImagePath,
                        onImageSelected: (imagePath) {
                          setState(() {
                            _profileImagePath = imagePath;
                            _hasChanges = true;
                          });
                        },
                      ),

                      SizedBox(height: 4.h),

                      // Personal Information Form
                      PersonalInfoFormWidget(
                        nameController: _nameController,
                        phoneController: _phoneController,
                        emailController: _emailController,
                        addressController: _addressController,
                        bioController: _bioController,
                        birthdayController: _birthdayController,
                        selectedBloodGroup: _selectedBloodGroup,
                        currentAccountType: _currentAccountType,
                        selectedBirthday: _selectedBirthday,
                        fieldErrors: _fieldErrors,
                        nameFocus: _nameFocus,
                        phoneFocus: _phoneFocus,
                        emailFocus: _emailFocus,
                        addressFocus: _addressFocus,
                        bioFocus: _bioFocus,
                        onBirthdaySelected: (birthday) {
                          setState(() {
                            _selectedBirthday = birthday;
                            _birthdayController.text =
                                '${birthday.day}/${birthday.month}/${birthday.year}';
                            _hasChanges = true;
                          });
                        },
                      ),

                      SizedBox(height: 4.h),

                      // Location Update Section
                      LocationUpdateSectionWidget(
                        currentLocation: _currentLocation,
                        onLocationUpdated: (location) {
                          setState(() {
                            _currentLocation = location;
                            _hasChanges = true;
                          });
                        },
                      ),

                      SizedBox(height: 4.h),

                      // Emergency Contacts
                      EmergencyContactsWidget(
                        contacts: _emergencyContacts,
                        onContactsChanged: (contacts) {
                          setState(() {
                            _emergencyContacts = contacts;
                            _hasChanges = true;
                          });
                        },
                      ),

                      SizedBox(height: 4.h),

                      // Account Type Switch
                      AccountTypeSwitchWidget(
                        currentAccountType: _currentAccountType ?? 'donor',
                        onAccountTypeChanged: (accountType) {
                          setState(() {
                            _currentAccountType = accountType;
                            _hasChanges = true;
                          });
                        },
                      ),

                      SizedBox(height: 6.h),

                      // Save Changes Button
                      SaveChangesButtonWidget(
                        hasChanges: _hasChanges,
                        isLoading: _isLoading,
                        onSave: _saveProfile,
                      ),

                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}