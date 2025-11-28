import 'package:flutter/material.dart';
import '../models/conversation.dart';
import '../models/user.dart';
import '../services/firestore_service.dart';

class ConversationsProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<Conversation> _conversations = [];
  String _currentFilter = 'all';
  bool _isLoading = false;
  String? _error;

  List<Conversation> get conversations => _conversations;
  String get currentFilter => _currentFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get unread count
  int get unreadCount {
    return _conversations.fold(0, (sum, conv) => sum + conv.unreadCount);
  }

  // Load conversations
  void loadConversations(User user) {
    print('🔄 Loading conversations for user: ${user.email}, role: ${user.role}, filter: $_currentFilter');
    _isLoading = true;
    notifyListeners();

    _firestoreService
        .getConversationsStream(
          userId: user.id,
          userRole: user.role,
          filter: _currentFilter,
          companyId: user.companyId,
        )
        .listen(
          (conversations) {
            print('✅ Received ${conversations.length} conversations from Firestore');
            _conversations = conversations;
            _isLoading = false;
            _error = null;
            notifyListeners();
          },
          onError: (error) {
            print('❌ Error loading conversations: $error');
            _error = error.toString();
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  // Change filter
  void changeFilter(String filter, User user) {
    _currentFilter = filter;
    loadConversations(user);
  }

  // Assign conversation
  Future<bool> assignConversation(
    String conversationId,
    String operatorId,
    String operatorName,
  ) async {
    try {
      await _firestoreService.assignConversation(
        conversationId,
        operatorId,
        operatorName,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Transfer conversation
  Future<bool> transferConversation(
    String conversationId,
    String newOperatorId,
    String newOperatorName,
  ) async {
    try {
      await _firestoreService.transferConversation(
        conversationId,
        newOperatorId,
        newOperatorName,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update conversation status
  Future<bool> updateStatus(String conversationId, String status) async {
    try {
      await _firestoreService.updateConversationStatus(conversationId, status);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Toggle bot
  Future<bool> toggleBot(String conversationId, bool isBotActive) async {
    try {
      await _firestoreService.toggleBotStatus(conversationId, isBotActive);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mark as read
  Future<void> markAsRead(String conversationId) async {
    try {
      await _firestoreService.markConversationAsRead(conversationId);
    } catch (e) {
      print('Error marking as read: $e');
    }
  }

  // Search conversations
  Future<List<Conversation>> searchConversations(
    String query,
    User user,
  ) async {
    try {
      return await _firestoreService.searchConversations(
        query,
        user.id,
        user.role,
        user.companyId,
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
