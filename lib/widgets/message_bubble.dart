import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/message.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/theme.dart';

class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    // Mensagens do cliente (WhatsApp) vêm sem senderId ou com senderId do cliente
    // Mensagens do operador têm senderId do operador
    // Mensagens do bot têm isFromBot = true
    final isFromClient = !message.isFromBot && (message.senderId == null || message.senderName == null);
    final isFromOperator = !message.isFromBot && message.senderId != null && message.senderName != null;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment:
            isFromClient ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (!isFromClient) const Spacer(),
          
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isFromClient
                    ? AppTheme.clientMessageBg
                    : AppTheme.operatorMessageBg,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isFromClient ? 4 : 16),
                  bottomRight: Radius.circular(isFromClient ? 16 : 4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sender name (if from operator)
                  if (isFromOperator && message.senderName != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        message.senderName!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  
                  // Message content
                  if (message.isText)
                    Text(
                      message.content,
                      style: const TextStyle(fontSize: 15),
                    ),
                  
                  // Media content
                  if (message.isMedia) _buildMediaContent(),
                  
                  const SizedBox(height: 4),
                  
                  // Timestamp and status
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Helpers.formatDate(message.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                      
                      // Status icon (for sent messages from operator)
                      if (isFromOperator) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.hasError
                              ? Icons.error_outline
                              : message.isSending
                                  ? Icons.access_time
                                  : Icons.done_all,
                          size: 14,
                          color: message.hasError
                              ? Colors.red
                              : Colors.grey[600],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          if (isFromClient) const Spacer(),
        ],
      ),
    );
  }

  Widget _buildMediaContent() {
    if (message.isImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: message.mediaUrl ?? '',
          width: 200,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            width: 200,
            height: 200,
            color: Colors.grey[300],
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            width: 200,
            height: 200,
            color: Colors.grey[300],
            child: const Icon(Icons.error),
          ),
        ),
      );
    }
    
    if (message.isVideo) {
      return Container(
        width: 200,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Icon(
            Icons.play_circle_outline,
            size: 48,
            color: Colors.white,
          ),
        ),
      );
    }
    
    if (message.isAudio) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.audiotrack, size: 20),
            const SizedBox(width: 8),
            Text(message.mediaFileName ?? 'Audio'),
          ],
        ),
      );
    }
    
    if (message.isDocument) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.mediaFileName ?? 'Document',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (message.mediaFileSize != null)
                  Text(
                    Helpers.formatFileSize(message.mediaFileSize!),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    
    return const SizedBox.shrink();
  }
}
