import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/conversation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/messages_provider.dart';
import '../../providers/conversations_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final Conversation conversation;

  const ChatScreen({
    super.key,
    required this.conversation,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    
    // Load messages
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MessagesProvider>().loadMessages(widget.conversation.id);
      
      // Mark as read
      context.read<ConversationsProvider>().markAsRead(widget.conversation.id);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final authProvider = context.read<AuthProvider>();
    final messagesProvider = context.read<MessagesProvider>();
    final user = authProvider.currentUser;

    if (user == null) return;

    // Clear input immediately
    _messageController.clear();

    // Send message
    final success = await messagesProvider.sendMessage(
      conversationId: widget.conversation.id,
      content: content,
      senderId: user.id,
      senderName: user.name,
    );

    if (!success && mounted) {
      Helpers.showSnackBar(
        context,
        messagesProvider.error ?? AppStrings.errorGeneric,
        isError: true,
      );
    }
  }

  Future<void> _assignConversation() async {
    final authProvider = context.read<AuthProvider>();
    final conversationsProvider = context.read<ConversationsProvider>();
    final user = authProvider.currentUser;

    if (user == null) return;

    final success = await conversationsProvider.assignConversation(
      widget.conversation.id,
      user.id,
      user.name,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSnackBar(context, 'Conversa atribuída com sucesso!');
    } else {
      Helpers.showSnackBar(
        context,
        conversationsProvider.error ?? AppStrings.errorGeneric,
        isError: true,
      );
    }
  }

  void _showActionsMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.pause),
                title: Text(widget.conversation.isPaused
                    ? AppStrings.resumeConversation
                    : AppStrings.pauseConversation),
                onTap: () {
                  Navigator.pop(context);
                  _togglePause();
                },
              ),
              ListTile(
                leading: const Icon(Icons.archive),
                title: const Text(AppStrings.archiveConversation),
                onTap: () {
                  Navigator.pop(context);
                  _archiveConversation();
                },
              ),
              ListTile(
                leading: const Icon(Icons.transfer_within_a_station),
                title: const Text(AppStrings.transferConversation),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Show transfer dialog
                },
              ),
              ListTile(
                leading: Icon(
                  widget.conversation.isBotActive
                      ? Icons.smart_toy_outlined
                      : Icons.smart_toy,
                ),
                title: const Text(AppStrings.toggleBot),
                onTap: () {
                  Navigator.pop(context);
                  _toggleBot();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _togglePause() async {
    final conversationsProvider = context.read<ConversationsProvider>();
    final newStatus = widget.conversation.isPaused
        ? AppConstants.statusActive
        : AppConstants.statusPaused;

    await conversationsProvider.updateStatus(widget.conversation.id, newStatus);
  }

  Future<void> _archiveConversation() async {
    final conversationsProvider = context.read<ConversationsProvider>();
    await conversationsProvider.updateStatus(
      widget.conversation.id,
      AppConstants.statusClosed,
    );
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _toggleBot() async {
    final conversationsProvider = context.read<ConversationsProvider>();
    await conversationsProvider.toggleBot(
      widget.conversation.id,
      !widget.conversation.isBotActive,
    );
  }

  @override
  Widget build(BuildContext context) {
    final messagesProvider = context.watch<MessagesProvider>();
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.conversation.clientName),
            Text(
              Helpers.formatPhoneNumber(widget.conversation.clientPhone),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showActionsMenu,
          ),
        ],
      ),
      body: Column(
        children: [
          // Assign button (if not assigned)
          if (!widget.conversation.isAssigned)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: AppConstants.accentColor.withOpacity(0.2),
              child: ElevatedButton(
                onPressed: _assignConversation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.accentColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text(AppStrings.takeConversation),
              ),
            ),

          // Messages list
          Expanded(
            child: messagesProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : messagesProvider.error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Erro ao carregar mensagens',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              messagesProvider.error!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                messagesProvider.clearError();
                                messagesProvider.loadMessages(widget.conversation.id);
                              },
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      )
                    : messagesProvider.messages.isEmpty
                        ? const Center(
                            child: Text('Nenhuma mensagem ainda'),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            reverse: true,
                            padding: const EdgeInsets.all(16),
                            itemCount: messagesProvider.messages.length,
                            itemBuilder: (context, index) {
                              final message = messagesProvider.messages[index];
                              return MessageBubble(message: message);
                            },
                          ),
          ),

          // Input area
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Attachment button
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: () {
                    // TODO: Implement file picker
                  },
                ),

                // Text input
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: AppStrings.typeMessage,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),

                const SizedBox(width: 8),

                // Send button
                messagesProvider.isSending
                    ? const SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.send),
                        color: AppConstants.primaryColor,
                        onPressed: _sendMessage,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
