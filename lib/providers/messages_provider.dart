import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/message.dart';
import '../services/firestore_service.dart';
import '../services/messaging_service.dart';

class MessagesProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final MessagingService _messagingService = MessagingService();
  
  List<Message> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _error;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;

  // Load messages for a conversation
  void loadMessages(String conversationId) {
    print('📨 Loading messages for conversation: $conversationId');
    _isLoading = true;
    notifyListeners();

    _firestoreService.getMessagesStream(conversationId).listen(
      (messages) {
        print('✅ Received ${messages.length} messages');
        _messages = messages;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        print('❌ Error loading messages: $error');
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // Send text message
  Future<bool> sendMessage({
    required String conversationId,
    required String content,
    required String senderId,
    required String senderName,
  }) async {
    if (content.trim().isEmpty) return false;

    _isSending = true;
    notifyListeners();

    try {
      // Create message object
      final message = Message(
        id: const Uuid().v4(),
        conversationId: conversationId,
        content: content.trim(),
        type: 'text',
        isFromBot: false,
        senderId: senderId,
        senderName: senderName,
        status: 'sending',
        timestamp: DateTime.now(),
      );

      // Add to Firestore (optimistic update)
      await _firestoreService.sendMessage(message);

      // Send via backend API (will handle WhatsApp sending)
      try {
        await _messagingService.sendMessage(
          conversationId: conversationId,
          content: content.trim(),
          senderId: senderId,
        );
      } catch (e) {
        print('⚠️ Warning: Failed to send via backend API: $e');
        // Continue anyway - message is already in Firestore
      }

      _isSending = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  // Send media message
  Future<bool> sendMediaMessage({
    required String conversationId,
    required String filePath,
    required String fileName,
    required String type,
    required String senderId,
    required String senderName,
  }) async {
    _isSending = true;
    notifyListeners();

    try {
      // Upload media file
      final mediaUrl = await _messagingService.uploadMedia(filePath, fileName);

      // Create message object
      final message = Message(
        id: const Uuid().v4(),
        conversationId: conversationId,
        content: fileName,
        type: type,
        isFromBot: false,
        senderId: senderId,
        senderName: senderName,
        status: 'sending',
        timestamp: DateTime.now(),
        mediaUrl: mediaUrl,
        mediaFileName: fileName,
      );

      // Add to Firestore
      await _firestoreService.sendMessage(message);

      // Send via backend API
      try {
        await _messagingService.sendMessage(
          conversationId: conversationId,
          content: fileName,
          senderId: senderId,
          type: type,
          mediaUrl: mediaUrl,
        );
      } catch (e) {
        print('⚠️ Warning: Failed to send media via backend API: $e');
        // Continue anyway - message is already in Firestore
      }

      _isSending = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  // Clear messages
  void clearMessages() {
    _messages = [];
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
