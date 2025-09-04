import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AccountTypeSwitchWidget extends StatelessWidget {
  final String currentAccountType;
  final Function(String) onAccountTypeChanged;

  const AccountTypeSwitchWidget({
    super.key,
    required this.currentAccountType,
    required this.onAccountTypeChanged,
  });

  Future<void> _showAccountSwitchConfirmation(
    BuildContext context,
    String newAccountType,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'swap_horiz',
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Switch Account Type'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to switch from ${_getAccountTypeLabel(currentAccountType)} to ${_getAccountTypeLabel(newAccountType)}?',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .secondary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'info',
                        color: Theme.of(context).colorScheme.secondary,
                        size: 16,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Important Information',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    '• Your profile data will be preserved\n• You will get access to ${newAccountType} features\n• Previous ${currentAccountType} history remains accessible',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.8),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Switch Account'),
          ),
        ],
      ),
    );

    if (result == true) {
      onAccountTypeChanged(newAccountType);
      _showSwitchSuccessMessage(context, newAccountType);
    }
  }

  void _showSwitchSuccessMessage(BuildContext context, String newAccountType) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text('Switched to ${_getAccountTypeLabel(newAccountType)} account'),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        duration: Duration(seconds: 3),
      ),
    );
  }

  String _getAccountTypeLabel(String accountType) {
    switch (accountType) {
      case 'donor':
        return 'Donor';
      case 'recipient':
        return 'Recipient';
      default:
        return 'Unknown';
    }
  }

  IconData _getAccountTypeIcon(String accountType) {
    switch (accountType) {
      case 'donor':
        return Icons.favorite;
      case 'recipient':
        return Icons.local_hospital;
      default:
        return Icons.person;
    }
  }

  Color _getAccountTypeColor(BuildContext context, String accountType) {
    switch (accountType) {
      case 'donor':
        return Theme.of(context).colorScheme.primary;
      case 'recipient':
        return Theme.of(context).colorScheme.secondary;
      default:
        return Theme.of(context).colorScheme.onSurface;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Text(
          'Account Type',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        SizedBox(height: 1.h),
        Text(
          'Switch between donor and recipient roles',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
              ),
        ),
        SizedBox(height: 3.h),

        // Current account type display
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: _getAccountTypeColor(context, currentAccountType)
                .withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _getAccountTypeColor(context, currentAccountType)
                  .withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: _getAccountTypeColor(context, currentAccountType),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getAccountTypeIcon(currentAccountType),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Account Type',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.7),
                          ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      _getAccountTypeLabel(currentAccountType),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _getAccountTypeColor(
                                context, currentAccountType),
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .tertiary
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: 'verified',
                      color: Theme.of(context).colorScheme.tertiary,
                      size: 14,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      'Active',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 3.h),

        // Switch account button
        SizedBox(
          width: double.infinity,
          height: 6.h,
          child: OutlinedButton.icon(
            onPressed: () {
              final newAccountType =
                  currentAccountType == 'donor' ? 'recipient' : 'donor';
              _showAccountSwitchConfirmation(context, newAccountType);
            },
            icon: CustomIconWidget(
              iconName: 'swap_horiz',
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            label: Text(
              'Switch to ${currentAccountType == 'donor' ? 'Recipient' : 'Donor'}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            ),
          ),
        ),

        SizedBox(height: 2.h),

        // Account features info
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color:
                Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'lightbulb',
                    color: Theme.of(context).colorScheme.tertiary,
                    size: 16,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Account Features',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Text(
                currentAccountType == 'donor'
                    ? 'As a Donor: Donate blood, view emergency requests, upload certificates, track donation history'
                    : 'As a Recipient: Request blood, find nearby donors, emergency blood requests, donor messaging',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.8),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
