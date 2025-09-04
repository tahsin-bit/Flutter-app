import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

/// Service for managing real-time messaging between donors and recipients
class MessageService {
  static final SupabaseClient _client = SupabaseService.client;
  static RealtimeChannel? _messagesChannel;

  /// Message model
  static Map<String, dynamic> createMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required String content,
    String messageType = 'text',
    Map<String, dynamic>? metadata,
  }) {
    return {
      'conversation_id': conversationId,
      'sender_id': senderId,
      'recipient_id': recipientId,
      'content': content,
      'message_type': messageType,
      'metadata': metadata,
      'created_at': DateTime.now().toIso8601String(),
      'is_read': false,
    };
  }

  /// Conversation model
  static Map<String, dynamic> createConversation({
    required String donorId,
    required String recipientId,
    String? lastMessage,
    DateTime? lastMessageAt,
  }) {
    return {
      'donor_id': donorId,
      'recipient_id': recipientId,
      'last_message': lastMessage,
      'last_message_at': lastMessageAt?.toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  /// Get conversations for current user
  static Future<List<Map<String, dynamic>>> getConversations() async {
    try {
      final userId = SupabaseService.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      // Mock data for development - replace with actual Supabase query
      return [
        {
          'id': '1',
          'donor_id': userId,
          'recipient_id': 'recipient_1',
          'last_message': 'Blood needed urgently for emergency',
          'last_message_at':
              DateTime.now().subtract(Duration(minutes: 5)).toIso8601String(),
          'unread_count': 2,
          'contact_name': 'Ahmed Rahman',
          'contact_blood_type': 'O+',
          'contact_avatar':
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
          'is_online': true,
          'user_type': 'recipient',
        },
        {
          'id': '2',
          'donor_id': 'donor_2',
          'recipient_id': userId,
          'last_message': 'I can donate tomorrow morning',
          'last_message_at':
              DateTime.now().subtract(Duration(hours: 2)).toIso8601String(),
          'unread_count': 0,
          'contact_name': 'Fatima Khan',
          'contact_blood_type': 'B+',
          'contact_avatar':
              'https://images.unsplash.com/photo-1494790108755-2616b332c44c?w=150&h=150&fit=crop&crop=face',
          'is_online': false,
          'user_type': 'donor',
        },
        {
          'id': '3',
          'donor_id': userId,
          'recipient_id': 'recipient_3',
          'last_message': 'Thank you for your willingness to help',
          'last_message_at':
              DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
          'unread_count': 1,
          'contact_name': 'Dr. Shahid Ahmed',
          'contact_blood_type': 'AB-',
          'contact_avatar':
              'https://images.unsplash.com/photo-1582750433449-648ed127bb54?w=150&h=150&fit=crop&crop=face',
          'is_online': true,
          'is_emergency': true,
          'user_type': 'recipient',
        },
      ];
    } catch (e) {
      print('Error fetching conversations: $e');
      rethrow;
    }
  }

  /// Get messages for a conversation
  static Future<List<Map<String, dynamic>>> getMessages(
      String conversationId) async {
    try {
      final userId = SupabaseService.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      // Mock data for development - replace with actual Supabase query
      return [
        {
          'id': '1',
          'conversation_id': conversationId,
          'sender_id': 'recipient_1',
          'recipient_id': userId,
          'content':
              'Hello, I urgently need B+ blood for my father\'s surgery tomorrow.',
          'message_type': 'text',
          'created_at':
              DateTime.now().subtract(Duration(hours: 2)).toIso8601String(),
          'is_read': true,
          'is_emergency': true,
        },
        {
          'id': '2',
          'conversation_id': conversationId,
          'sender_id': userId,
          'recipient_id': 'recipient_1',
          'content': 'I can help. What hospital are you at?',
          'message_type': 'text',
          'created_at': DateTime.now()
              .subtract(Duration(hours: 1, minutes: 45))
              .toIso8601String(),
          'is_read': true,
          'is_emergency': false,
        },
        {
          'id': '3',
          'conversation_id': conversationId,
          'sender_id': 'recipient_1',
          'recipient_id': userId,
          'content':
              'Square Hospital, Panthapath. Surgery is at 10 AM tomorrow.',
          'message_type': 'text',
          'created_at': DateTime.now()
              .subtract(Duration(hours: 1, minutes: 30))
              .toIso8601String(),
          'is_read': true,
          'is_emergency': false,
        },
        {
          'id': '4',
          'conversation_id': conversationId,
          'sender_id': userId,
          'recipient_id': 'recipient_1',
          'content':
              'I\'ll be there by 9 AM. Here\'s my contact: +8801712345678',
          'message_type': 'contact',
          'created_at':
              DateTime.now().subtract(Duration(hours: 1)).toIso8601String(),
          'is_read': false,
          'metadata': {
            'phone_number': '+8801712345678',
            'contact_name': 'Your Donor'
          },
        },
        {
          'id': '5',
          'conversation_id': conversationId,
          'sender_id': 'recipient_1',
          'recipient_id': userId,
          'content': 'Thank you so much! You\'re saving a life.',
          'message_type': 'text',
          'created_at':
              DateTime.now().subtract(Duration(minutes: 30)).toIso8601String(),
          'is_read': false,
          'is_emergency': false,
        },
      ];
    } catch (e) {
      print('Error fetching messages: $e');
      rethrow;
    }
  }

  /// Send a message
  static Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String recipientId,
    required String content,
    String messageType = 'text',
    Map<String, dynamic>? metadata,
    bool isEmergency = false,
  }) async {
    try {
      final userId = SupabaseService.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final message = createMessage(
        conversationId: conversationId,
        senderId: userId,
        recipientId: recipientId,
        content: content,
        messageType: messageType,
        metadata: metadata,
      );

      // Add emergency flag if needed
      if (isEmergency) {
        message['is_emergency'] = true;
      }

      // Mock successful response - replace with actual Supabase insert
      message['id'] = DateTime.now().millisecondsSinceEpoch.toString();

      return message;
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }

  /// Mark message as read
  static Future<void> markMessageAsRead(String messageId) async {
    try {
      // Mock implementation - replace with actual Supabase update
      print('Marking message $messageId as read');
    } catch (e) {
      print('Error marking message as read: $e');
      rethrow;
    }
  }

  /// Subscribe to real-time messages for a conversation
  static void subscribeToMessages(
      String conversationId, Function(Map<String, dynamic>) onMessage) {
    try {
      _messagesChannel?.unsubscribe();

      // Mock real-time subscription - replace with actual Supabase realtime
      // This would typically be:
      // _messagesChannel = _client.channel('messages:$conversationId')
      //   .on(RealtimeListenTypes.postgresChanges,
      //       ChannelFilter(event: '*', schema: 'public', table: 'messages'),
      //       (payload, [ref]) => onMessage(payload))
      //   .subscribe();

      print('Subscribed to messages for conversation: $conversationId');
    } catch (e) {
      print('Error subscribing to messages: $e');
    }
  }

  /// Unsubscribe from real-time messages
  static void unsubscribeFromMessages() {
    try {
      _messagesChannel?.unsubscribe();
      _messagesChannel = null;
    } catch (e) {
      print('Error unsubscribing from messages: $e');
    }
  }

  /// Search conversations by contact name or blood type
  static Future<List<Map<String, dynamic>>> searchConversations(
      String query) async {
    try {
      final conversations = await getConversations();

      if (query.isEmpty) return conversations;

      return conversations.where((conversation) {
        final contactName =
            conversation['contact_name']?.toString().toLowerCase() ?? '';
        final bloodType =
            conversation['contact_blood_type']?.toString().toLowerCase() ?? '';
        final searchQuery = query.toLowerCase();

        return contactName.contains(searchQuery) ||
            bloodType.contains(searchQuery);
      }).toList();
    } catch (e) {
      print('Error searching conversations: $e');
      rethrow;
    }
  }
}
