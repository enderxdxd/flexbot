import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

/// Helper para adicionar dados de teste no Firestore
/// USE APENAS EM DESENVOLVIMENTO!
class SeedData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Adiciona mensagens de teste para uma conversa
  static Future<void> addTestMessages(String conversationId) async {
    print('🌱 Adicionando mensagens de teste para conversa: $conversationId');

    final messages = [
      {
        'conversationId': conversationId,
        'content': 'Olá! Como posso ajudar?',
        'type': 'text',
        'isFromBot': true,
        'senderId': 'bot',
        'senderName': 'Bot',
        'status': 'sent',
        'timestamp': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(minutes: 10)),
        ),
      },
      {
        'conversationId': conversationId,
        'content': 'Gostaria de saber sobre os produtos',
        'type': 'text',
        'isFromBot': false,
        'senderId': 'user123',
        'senderName': 'Cliente',
        'status': 'sent',
        'timestamp': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(minutes: 9)),
        ),
      },
      {
        'conversationId': conversationId,
        'content': 'Claro! Temos diversos produtos disponíveis. O que você procura?',
        'type': 'text',
        'isFromBot': true,
        'senderId': 'bot',
        'senderName': 'Bot',
        'status': 'sent',
        'timestamp': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(minutes: 8)),
        ),
      },
      {
        'conversationId': conversationId,
        'content': 'Quero saber sobre preços',
        'type': 'text',
        'isFromBot': false,
        'senderId': 'user123',
        'senderName': 'Cliente',
        'status': 'sent',
        'timestamp': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(minutes: 7)),
        ),
      },
      {
        'conversationId': conversationId,
        'content': 'Vou transferir você para um atendente humano que pode te ajudar melhor com os preços.',
        'type': 'text',
        'isFromBot': true,
        'senderId': 'bot',
        'senderName': 'Bot',
        'status': 'sent',
        'timestamp': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(minutes: 6)),
        ),
      },
    ];

    try {
      for (var messageData in messages) {
        await _firestore
            .collection(AppConstants.messagesCollection)
            .add(messageData);
        print('✅ Mensagem adicionada: ${messageData['content']}');
      }

      // Atualizar lastMessage e lastActivity da conversa
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update({
        'lastMessage': {
          'content': messages.last['content'],
          'timestamp': messages.last['timestamp'],
          'isFromBot': messages.last['isFromBot'],
        },
        'lastActivity': messages.last['timestamp'],
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Conversa atualizada com última mensagem');
      print('🎉 Mensagens de teste adicionadas com sucesso!');
    } catch (e) {
      print('❌ Erro ao adicionar mensagens de teste: $e');
      rethrow;
    }
  }

  /// Adiciona uma conversa de teste
  static Future<String> addTestConversation({
    required String companyId,
    String? userId,
  }) async {
    print('🌱 Adicionando conversa de teste');

    final conversationData = {
      'phoneNumber': '5517982226925',
      'contactName': 'Henrique',
      'avatar': null,
      'status': AppConstants.statusActive,
      'assignedTo': userId,
      'assignedToName': userId != null ? 'Operador Teste' : null,
      'department': null,
      'context': null,
      'tags': [],
      'priority': 'medium',
      'source': 'baileys',
      'lastMessage': null,
      'unreadCount': 0,
      'lastActivity': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'companyId': companyId,
    };

    try {
      final docRef = await _firestore
          .collection(AppConstants.conversationsCollection)
          .add(conversationData);

      print('✅ Conversa criada com ID: ${docRef.id}');

      // Adicionar mensagens para esta conversa
      await addTestMessages(docRef.id);

      return docRef.id;
    } catch (e) {
      print('❌ Erro ao criar conversa de teste: $e');
      rethrow;
    }
  }

  /// Limpa todas as mensagens de teste (USE COM CUIDADO!)
  static Future<void> clearTestMessages(String conversationId) async {
    print('🗑️ Removendo mensagens de teste da conversa: $conversationId');

    try {
      final snapshot = await _firestore
          .collection(AppConstants.messagesCollection)
          .where('conversationId', isEqualTo: conversationId)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      print('✅ ${snapshot.docs.length} mensagens removidas');
    } catch (e) {
      print('❌ Erro ao remover mensagens: $e');
      rethrow;
    }
  }
}
