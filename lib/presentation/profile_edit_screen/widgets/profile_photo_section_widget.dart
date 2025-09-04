import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ProfilePhotoSectionWidget extends StatelessWidget {
  final String? currentImagePath;
  final Function(String?) onImageSelected;

  const ProfilePhotoSectionWidget({
    super.key,
    this.currentImagePath,
    required this.onImageSelected,
  });

  Future<void> _showImageSelectionModal(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2))),
            SizedBox(height: 3.h),

            Text(
              'Update Profile Photo',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600)),
            SizedBox(height: 3.h),

            // Photo options
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _PhotoOptionButton(
                  icon: 'photo_camera',
                  label: 'Camera',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(context, ImageSource.camera);
                  }),
                _PhotoOptionButton(
                  icon: 'photo_library',
                  label: 'Gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(context, ImageSource.gallery);
                  }),
                if (currentImagePath != null)
                  _PhotoOptionButton(
                    icon: 'delete',
                    label: 'Remove',
                    color: Theme.of(context).colorScheme.error,
                    onTap: () {
                      Navigator.pop(context);
                      onImageSelected(null);
                    }),
              ]),
            SizedBox(height: 3.h),
          ])));
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    try {
      // Request permissions
      Permission permission = source == ImageSource.camera
          ? Permission.camera
          : Permission.photos;

      final status = await permission.request();
      if (!status.isGranted) {
        _showPermissionDeniedDialog(context, source);
        return;
      }

      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85);

      if (image != null) {
        onImageSelected(image.path);
        
        // Show success feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                CustomIconWidget(
                  iconName: 'check_circle',
                  color: Colors.white,
                  size: 20),
                SizedBox(width: 2.w),
                Text('Profile photo updated'),
              ]),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            duration: Duration(seconds: 2)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to select image'),
          backgroundColor: Theme.of(context).colorScheme.error));
    }
  }

  void _showPermissionDeniedDialog(BuildContext context, ImageSource source) {
    final String permissionType = source == ImageSource.camera ? 'camera' : 'photo library';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permission Required'),
        content: Text(
          'Please allow access to $permissionType in Settings to update your profile photo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Settings')),
        ]));
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          // Profile photo container
          GestureDetector(
            onTap: () => _showImageSelectionModal(context),
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: Offset(0, 4)),
                ]),
              child: ClipOval(
                child: currentImagePath != null
                    ? Image.file(
                        File(currentImagePath!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _DefaultAvatarWidget())
                    : _DefaultAvatarWidget()))),
          
          SizedBox(height: 2.h),

          // Camera icon overlay
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => _showImageSelectionModal(context),
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 2)),
                child: CustomIconWidget(
                  iconName: 'photo_camera',
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 20)))),

          SizedBox(height: 1.h),

          // Change photo text
          GestureDetector(
            onTap: () => _showImageSelectionModal(context),
            child: Text(
              'Change Profile Photo',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500))),
        ]));
  }
}

class _DefaultAvatarWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
      child: Center(
        child: CustomIconWidget(
          iconName: 'person',
          color: Theme.of(context).colorScheme.primary,
          size: 40)));
  }
}

class _PhotoOptionButton extends StatelessWidget {
  final String icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _PhotoOptionButton({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ?? Theme.of(context).colorScheme.primary;
    
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 16.w,
            height: 16.w,
            decoration: BoxDecoration(
              color: buttonColor.withValues(alpha: 0.1),
              shape: BoxShape.circle),
            child: Center(
              child: CustomIconWidget(
                iconName: icon,
                color: buttonColor,
                size: 28))),
          SizedBox(height: 1.h),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: buttonColor,
              fontWeight: FontWeight.w500)),
        ]));
  }
}