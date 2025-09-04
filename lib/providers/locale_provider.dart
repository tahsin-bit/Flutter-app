import 'package:flutter/material.dart';

class LocaleProvider with ChangeNotifier {
  Locale? _locale; // Null means use system locale

  Locale? get locale => _locale;

  void setLocale(Locale newLocale) {
    if (_locale != newLocale) {
      _locale = newLocale;
      notifyListeners();
    }
  }

  void clearLocale() {
    if (_locale != null) {
      _locale = null; // Use system locale
      notifyListeners();
    }
  }

  // Helper to set locale from string name
  void setLocaleFromString(String langName) {
    switch (langName.toLowerCase()) {
      case 'bangla':
        setLocale(const Locale('bn', 'BD'));
        break;
      case 'english':
        clearLocale(); // For English, we can clear to use system default or explicitly set en
        // setLocale(const Locale('en', 'US')); // Or explicitly set English
        break;
      case 'chakma':
      // Chakma language code might not be standard. Using a custom one for demonstration.
      // You might need to check the actual locale code for Chakma.
        setLocale(const Locale('ccp', 'BD')); // Assuming 'ccp' for Chakma, 'BD' for Bangladesh
        break;
      default:
        clearLocale(); // Fallback to system locale for unknown
    }
  }

  String getLanguageString() {
    if (_locale == null) return 'English'; // Default if system locale is used or cleared to English
    switch (_locale!.languageCode) {
      case 'bn':
        return 'Bangla';
      case 'en':
        return 'English';
      case 'ccp':
        return 'Chakma';
      default:
        return 'English';
    }
  }
}