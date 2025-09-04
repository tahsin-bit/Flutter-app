import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class EmergencyContactsWidget extends StatelessWidget {
  final List<String> contacts;
  final Function(List<String>) onContactsChanged;

  const EmergencyContactsWidget({
    super.key,
    required this.contacts,
    required this.onContactsChanged,
  });

  void _addContact() {
    final updatedContacts = List<String>.from(contacts);
    updatedContacts.add('');
    onContactsChanged(updatedContacts);
  }

  void _removeContact(int index) {
    final updatedContacts = List<String>.from(contacts);
    updatedContacts.removeAt(index);
    if (updatedContacts.isEmpty) {
      updatedContacts.add(''); // Always keep at least one field
    }
    onContactsChanged(updatedContacts);
  }

  void _updateContact(int index, String value) {
    final updatedContacts = List<String>.from(contacts);
    updatedContacts[index] = value;
    onContactsChanged(updatedContacts);
  }

  bool _isValidPhoneNumber(String phone) {
    return RegExp(r'^(\+880|880|0)?1[3-9]\d{8}$').hasMatch(phone);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Text(
              'Emergency Contacts',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            SizedBox(width: 2.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .tertiary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Optional',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.tertiary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Text(
          'Add family member contacts for emergency situations',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
              ),
        ),
        SizedBox(height: 3.h),

        // Contact fields
        ...contacts.asMap().entries.map((entry) {
          final index = entry.key;
          final contact = entry.value;
          final isValid = contact.isEmpty || _isValidPhoneNumber(contact);

          return Padding(
            padding: EdgeInsets.only(bottom: 3.h),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: contact,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    decoration: InputDecoration(
                      hintText: 'Emergency contact ${index + 1}',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(3.w),
                        child: CustomIconWidget(
                          iconName: 'contact_phone',
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                          size: 20,
                        ),
                      ),
                      suffixIcon: contacts.length > 1
                          ? GestureDetector(
                              onTap: () => _removeContact(index),
                              child: Padding(
                                padding: EdgeInsets.all(3.w),
                                child: CustomIconWidget(
                                  iconName: 'remove_circle',
                                  color: Theme.of(context).colorScheme.error,
                                  size: 20,
                                ),
                              ),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: !isValid
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).dividerColor,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: !isValid
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).dividerColor,
                        ),
                      ),
                      errorText: !isValid && contact.isNotEmpty
                          ? 'Invalid phone number format'
                          : null,
                    ),
                    onChanged: (value) => _updateContact(index, value),
                  ),
                ),
              ],
            ),
          );
        }).toList(),

        // Add contact button
        if (contacts.length < 5) // Limit to 5 emergency contacts
          GestureDetector(
            onTap: _addContact,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'add',
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Add Another Contact',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ),

        // Contact count info
        SizedBox(height: 2.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color:
                Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: 'info',
                color: Theme.of(context).colorScheme.tertiary,
                size: 16,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  'Emergency contacts will be notified in case of medical emergencies. Maximum 5 contacts allowed.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
