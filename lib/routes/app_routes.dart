import 'package:flutter/material.dart';
import '../presentation/doctor_appointment_booking_screen/doctor_appointment_booking_screen.dart';
import '../presentation/donor_dashboard/donor_dashboard.dart';
import '../presentation/donor_registration/donor_registration.dart';
import '../presentation/find_donors_screen/find_donors_screen.dart';
import '../presentation/forgot_password_screen/forgot_password_screen.dart';
import '../presentation/individual_chat_screen/individual_chat_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/marketplace_screen/marketplace_screen.dart';
import '../presentation/messages_screen/messages_screen.dart';
import '../presentation/profile_edit_screen/profile_edit_screen.dart';
import '../presentation/recipient_dashboard/recipient_dashboard.dart';
import '../presentation/recipient_registration/recipient_registration.dart';
import '../presentation/registration_type_selection/registration_type_selection.dart';
import '../presentation/recipient_settings_page/recipient_settings_page.dart';
import '../presentation/notification_page/notification_page.dart';

// নতুন ডোনার-নির্দিষ্ট স্ক্রিনগুলোর জন্য ইম্পোর্ট যোগ করা হয়েছে
import '../presentation/donor_notification_page/donor_notification_page.dart';
import '../presentation/donor_messages_screen/donor_messages_screen.dart';


class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String loginScreen = '/login-screen';
  static const String forgotPassword = '/forgot-password';
  static const String registrationTypeSelection =
      '/registration-type-selection';
  static const String accountTypeSelection = '/account-type-selection';
  static const String recipientRegistration = '/recipient-registration';
  static const String donorRegistration = '/donor-registration';
  static const String donorDashboard = '/donor-dashboard';
  static const String recipientDashboard = '/recipient-dashboard';
  static const String messagesScreen = '/messages-screen';
  static const String individualChatScreen = '/individual-chat-screen';
  static const String marketplaceScreen = '/marketplace-screen';
  static const String findDonorsScreen = '/find-donors-screen';
  static const String doctorAppointmentBookingScreen =
      '/doctor-appointment-booking-screen';
  static const String profileEditScreen = '/profile-edit-screen';
  static const String recipientSettings = '/recipient-settings';
  static const String notificationPage = '/notification-page';

  // নতুন ডোনার-নির্দিষ্ট রুট যোগ করা হয়েছে
  static const String donorNotificationPage = '/donor-notification-page';
  static const String donorMessagesScreen = '/donor-messages-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => LoginScreen(),
    loginScreen: (context) => LoginScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    registrationTypeSelection: (context) => const RegistrationTypeSelection(),
    recipientRegistration: (context) => RecipientRegistration(),
    donorRegistration: (context) => DonorRegistration(),
    donorDashboard: (context) => DonorDashboard(),
    recipientDashboard: (context) => RecipientDashboard(),
    messagesScreen: (context) => const MessagesScreen(),
    individualChatScreen: (context) {
      // ModalRoute থেকে আর্গুমেন্টগুলো নিরাপদে নিন
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      // যদি আর্গুমেন্ট না থাকে বা অসম্পূর্ণ থাকে, তাহলে একটি ফলব্যাক বা ত্রুটি স্ক্রিন দেখান
      if (args == null ||
          !args.containsKey('conversation_id') ||
          !args.containsKey('contact_name') ||
          !args.containsKey('contact_blood_type')) {
        return const Scaffold(
          body: Center(
            child: Text('Error: Missing chat arguments.'),
          ),
        );
      }
      return IndividualChatScreen(
        conversationId: args['conversation_id']!,
        contactName: args['contact_name']!,
        contactBloodType: args['contact_blood_type']!,
        contactAvatar: args['contact_avatar'],
        isOnline: args['is_online'] ?? false,
        userType: args['user_type'] ?? 'contact',
      );
    },
    marketplaceScreen: (context) => const MarketplaceScreen(),
    findDonorsScreen: (context) => const FindDonorsScreen(),
    doctorAppointmentBookingScreen: (context) =>
    const DoctorAppointmentBookingScreen(),
    profileEditScreen: (context) => const ProfileEditScreen(),
    recipientSettings: (context) => const RecipientSettingsPage(),
    notificationPage: (context) => const NotificationPage(),

    // এখানে নতুন রুটগুলো যোগ করা হয়েছে
    donorNotificationPage: (context) => const DonorNotificationPage(),
    donorMessagesScreen: (context) => const DonorMessagesScreen(),
    // TODO: Add your other routes here
  };
}
