import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../models/user.dart' as app_models;
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // CONVERSATIONS

  // Get conversations stream with filters
  Stream<List<Conversation>> getConversationsStream({
    required String userId,
    required String userRole,
    String? filter, // 'all', 'waiting', 'active', 'closed'
    String? companyId,
  }) {
    print('📊 Firestore Query - userId: $userId, role: $userRole, filter: $filter, companyId: $companyId');
    Query query = _firestore.collection(AppConstants.conversationsCollection);

    // Apply company filter
    if (companyId != null) {
      query = query.where('companyId', isEqualTo: companyId);
    }

    // Apply status filter based on new filter options
    if (filter == 'waiting') {
      query = query.where('status', isEqualTo: AppConstants.statusPending);
    } else if (filter == 'active') {
      query = query.where('status', isEqualTo: AppConstants.statusActive);
    } else if (filter == 'closed') {
      query = query.where('status', isEqualTo: AppConstants.statusClosed);
    }
    // For 'all', don't filter by status

    // Order by last activity time (most recent first)
    query = query.orderBy('lastActivity', descending: true);

    // Limit results
    query = query.limit(AppConstants.conversationsPageSize);

    return query.snapshots().map((snapshot) {
      print('📦 Firestore returned ${snapshot.docs.length} documents');
      return snapshot.docs.map((doc) {
        try {
          print('📄 Processing doc: ${doc.id}');
          return Conversation.fromFirestore(doc);
        } catch (e) {
          print('❌ Error parsing doc ${doc.id}: $e');
          print('📋 Doc data: ${doc.data()}');
          rethrow;
        }
      }).toList();
    });
  }

  // Get single conversation
  Future<Conversation?> getConversation(String conversationId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .get();

      if (!doc.exists) return null;

      return Conversation.fromFirestore(doc);
    } catch (e) {
      print('Error getting conversation: $e');
      return null;
    }
  }

  // Assign conversation to operator
  Future<void> assignConversation(
    String conversationId,
    String operatorId,
    String operatorName,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update({
        'assignedTo': operatorId,
        'assignedToName': operatorName,
        'status': AppConstants.statusActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Erro ao atribuir conversa: $e');
    }
  }

  // Transfer conversation to another operator
  Future<void> transferConversation(
    String conversationId,
    String newOperatorId,
    String newOperatorName,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update({
        'assignedTo': newOperatorId,
        'assignedToName': newOperatorName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Erro ao transferir conversa: $e');
    }
  }

  // Update conversation status
  Future<void> updateConversationStatus(
    String conversationId,
    String status,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Erro ao atualizar status: $e');
    }
  }

  // Toggle bot status
  Future<void> toggleBotStatus(
    String conversationId,
    bool isBotActive,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update({
        'isBotActive': isBotActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Erro ao alterar status do bot: $e');
    }
  }

  // Mark conversation as read
  Future<void> markConversationAsRead(String conversationId) async {
    try {
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update({
        'unreadCount': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error marking conversation as read: $e');
    }
  }

  // MESSAGES

  // Get messages stream for a conversation
  Stream<List<Message>> getMessagesStream(String conversationId) {
    print('📨 Setting up messages stream for conversation: $conversationId');
    return _firestore
        .collection(AppConstants.messagesCollection)
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('timestamp', descending: true)
        .limit(AppConstants.messagesPageSize)
        .snapshots()
        .map((snapshot) {
      print('📦 Messages snapshot received: ${snapshot.docs.length} documents');
      return snapshot.docs.map((doc) {
        try {
          print('📄 Processing message doc: ${doc.id}');
          return Message.fromFirestore(doc);
        } catch (e) {
          print('❌ Error parsing message ${doc.id}: $e');
          print('📋 Message data: ${doc.data()}');
          rethrow;
        }
      }).toList();
    });
  }

  // Load more messages (pagination)
  Future<List<Message>> loadMoreMessages(
    String conversationId,
    DocumentSnapshot lastDocument,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.messagesCollection)
          .where('conversationId', isEqualTo: conversationId)
          .orderBy('timestamp', descending: true)
          .startAfterDocument(lastDocument)
          .limit(AppConstants.messagesPageSize)
          .get();

      return snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error loading more messages: $e');
      return [];
    }
  }

  // Send message (add to Firestore, backend will handle WhatsApp sending)
  Future<Message?> sendMessage(Message message) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.messagesCollection)
          .add(message.toMap());

      // Update conversation's last message
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(message.conversationId)
          .update({
        'lastMessage': message.content,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Get the created message
      final doc = await docRef.get();
      return Message.fromFirestore(doc);
    } catch (e) {
      throw Exception('Erro ao enviar mensagem: $e');
    }
  }

  // USERS

  // Get operators list for transfer
  Future<List<app_models.User>> getOperators(String? companyId) async {
    try {
      Query query = _firestore.collection(AppConstants.usersCollection);

      if (companyId != null) {
        query = query.where('companyId', isEqualTo: companyId);
      }

      query = query.where('role', whereIn: [
        AppConstants.roleOperator,
        AppConstants.roleSupervisor,
      ]);

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => app_models.User.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting operators: $e');
      return [];
    }
  }

  // Search conversations
  Future<List<Conversation>> searchConversations(
    String query,
    String userId,
    String userRole,
    String? companyId,
  ) async {
    try {
      Query firestoreQuery =
          _firestore.collection(AppConstants.conversationsCollection);

      if (companyId != null) {
        firestoreQuery = firestoreQuery.where('companyId', isEqualTo: companyId);
      }

      // Note: Firestore doesn't support full-text search
      // This is a basic implementation, consider using Algolia or similar for production
      final snapshot = await firestoreQuery.get();

      final conversations = snapshot.docs
          .map((doc) => Conversation.fromFirestore(doc))
          .where((conv) {
        final searchLower = query.toLowerCase();
        return conv.clientName.toLowerCase().contains(searchLower) ||
            conv.clientPhone.contains(query);
      }).toList();

      return conversations;
    } catch (e) {
      print('Error searching conversations: $e');
      return [];
    }
  }
}
