import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String conversationId;
  final String content;
  final String type; // text, image, video, audio, document
  final bool isFromBot;
  final String? senderId;
  final String? senderName;
  final String status; // sending, sent, delivered, read, error
  final DateTime timestamp;
  final String? mediaUrl;
  final String? mediaFileName;
  final int? mediaFileSize;
  final Map<String, dynamic>? metadata;

  Message({
    required this.id,
    required this.conversationId,
    required this.content,
    this.type = 'text',
    required this.isFromBot,
    this.senderId,
    this.senderName,
    this.status = 'sent',
    required this.timestamp,
    this.mediaUrl,
    this.mediaFileName,
    this.mediaFileSize,
    this.metadata,
  });

  // Create Message from Firestore document
  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Message(
      id: doc.id,
      conversationId: data['conversationId'] ?? '',
      content: data['content'] ?? '',
      type: data['type'] ?? 'text',
      isFromBot: data['isFromBot'] ?? false,
      senderId: data['senderId'],
      senderName: data['senderName'],
      status: data['status'] ?? 'sent',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      mediaUrl: data['mediaUrl'],
      mediaFileName: data['mediaFileName'],
      mediaFileSize: data['mediaFileSize'],
      metadata: data['metadata'] is Map<String, dynamic>
          ? data['metadata'] as Map<String, dynamic>
          : null,
    );
  }

  // Convert Message to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'content': content,
      'type': type,
      'isFromBot': isFromBot,
      'senderId': senderId,
      'senderName': senderName,
      'status': status,
      'timestamp': Timestamp.fromDate(timestamp),
      'mediaUrl': mediaUrl,
      'mediaFileName': mediaFileName,
      'mediaFileSize': mediaFileSize,
      'metadata': metadata,
    };
  }

  // Check if message is text
  bool get isText => type == 'text';

  // Check if message is media
  bool get isMedia => ['image', 'video', 'audio', 'document'].contains(type);

  // Check if message is image
  bool get isImage => type == 'image';

  // Check if message is video
  bool get isVideo => type == 'video';

  // Check if message is audio
  bool get isAudio => type == 'audio';

  // Check if message is document
  bool get isDocument => type == 'document';

  // Check if message is from user (client)
  bool get isFromUser => !isFromBot;

  // Check if message is sending
  bool get isSending => status == 'sending';

  // Check if message has error
  bool get hasError => status == 'error';

  // Copy with method
  Message copyWith({
    String? id,
    String? conversationId,
    String? content,
    String? type,
    bool? isFromBot,
    String? senderId,
    String? senderName,
    String? status,
    DateTime? timestamp,
    String? mediaUrl,
    String? mediaFileName,
    int? mediaFileSize,
    Map<String, dynamic>? metadata,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      content: content ?? this.content,
      type: type ?? this.type,
      isFromBot: isFromBot ?? this.isFromBot,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaFileName: mediaFileName ?? this.mediaFileName,
      mediaFileSize: mediaFileSize ?? this.mediaFileSize,
      metadata: metadata ?? this.metadata,
    );
  }
}
