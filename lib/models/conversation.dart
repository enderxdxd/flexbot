import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;
  final String phoneNumber; // Telefone do cliente
  final String contactName; // Nome do cliente
  final String? avatar;
  final String status; // 'bot', 'human', 'waiting', 'closed'
  final String? assignedTo; // UID do operador
  final String? department;
  final Map<String, dynamic>? context; // Context do bot
  final List<String> tags;
  final String priority; // 'low', 'medium', 'high'
  final String source; // 'baileys', 'official'
  final Map<String, dynamic>? lastMessage;
  final int unreadCount;
  final DateTime? lastActivity;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.phoneNumber,
    required this.contactName,
    this.avatar,
    required this.status,
    this.assignedTo,
    this.department,
    this.context,
    this.tags = const [],
    this.priority = 'medium',
    this.source = 'baileys',
    this.lastMessage,
    this.unreadCount = 0,
    this.lastActivity,
    required this.createdAt,
    required this.updatedAt,
  });

  // Create Conversation from Firestore document
  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Conversation(
      id: doc.id,
      phoneNumber: data['phoneNumber'] ?? '',
      contactName: data['contactName'] ?? 'Cliente',
      avatar: data['avatar'],
      status: data['status'] ?? 'waiting',
      assignedTo: data['assignedTo'],
      department: data['department'],
      context: data['context'] is Map<String, dynamic>
          ? data['context'] as Map<String, dynamic>
          : null,
      tags: data['tags'] != null ? List<String>.from(data['tags']) : [],
      priority: data['priority'] ?? 'medium',
      source: data['source'] ?? 'baileys',
      lastMessage: data['lastMessage'] is Map<String, dynamic>
          ? data['lastMessage'] as Map<String, dynamic>
          : data['lastMessage'] is String
              ? {'content': data['lastMessage']}
              : null,
      unreadCount: data['unreadCount'] ?? 0,
      lastActivity: data['lastActivity'] != null
          ? (data['lastActivity'] as Timestamp).toDate()
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  // Convert Conversation to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'phoneNumber': phoneNumber,
      'contactName': contactName,
      'avatar': avatar,
      'status': status,
      'assignedTo': assignedTo,
      'department': department,
      'context': context,
      'tags': tags,
      'priority': priority,
      'source': source,
      'lastMessage': lastMessage,
      'unreadCount': unreadCount,
      'lastActivity': lastActivity,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Helper getters
  bool get isAssigned => assignedTo != null && assignedTo!.isNotEmpty;
  bool get isBot => status == 'bot';
  bool get isHuman => status == 'human';
  bool get isWaiting => status == 'waiting';
  bool get isClosed => status == 'closed';
  bool get isPaused => status == 'paused';
  
  // Compatibilidade com código antigo
  String get clientName => contactName;
  String get clientPhone => phoneNumber;
  String? get clientPhotoUrl => avatar;
  bool get isBotActive => status == 'bot';
  DateTime? get lastMessageAt => lastActivity;
  
  // Get last message text
  String? get lastMessageText {
    if (lastMessage == null) return null;
    return lastMessage!['content'] as String?;
  }

  // Copy with method
  Conversation copyWith({
    String? id,
    String? phoneNumber,
    String? contactName,
    String? avatar,
    String? status,
    String? assignedTo,
    String? department,
    Map<String, dynamic>? context,
    List<String>? tags,
    String? priority,
    String? source,
    Map<String, dynamic>? lastMessage,
    int? unreadCount,
    DateTime? lastActivity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Conversation(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      contactName: contactName ?? this.contactName,
      avatar: avatar ?? this.avatar,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      department: department ?? this.department,
      context: context ?? this.context,
      tags: tags ?? this.tags,
      priority: priority ?? this.priority,
      source: source ?? this.source,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      lastActivity: lastActivity ?? this.lastActivity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
