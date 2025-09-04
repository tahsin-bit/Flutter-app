import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneCopyExample extends StatefulWidget {
  @override
  _PhoneCopyExampleState createState() => _PhoneCopyExampleState();
}

class _PhoneCopyExampleState extends State<PhoneCopyExample> {
  final String? phoneNumber = "017XXXXXXXX"; // Test number

  // Helper function to copy phone number
  void _copyPhoneNumber(String? phoneNumber) async {
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      try {
        await Clipboard.setData(ClipboardData(text: phoneNumber));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Phone number copied to clipboard!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to copy phone number: ${e.toString()}'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        print('Error copying to clipboard: $e');
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Phone number not available'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Phone Copier")),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _copyPhoneNumber(phoneNumber),
          child: Text('Copy Phone Number'),
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: PhoneCopyExample(),
  ));
}
