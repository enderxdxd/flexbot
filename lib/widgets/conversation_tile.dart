import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:badges/badges.dart' as badges;
import '../models/conversation.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/theme.dart';

class ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(conversation.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              // TODO: Archive action
            },
            backgroundColor: AppTheme.warningColor,
            foregroundColor: Colors.white,
            icon: Icons.archive,
            label: 'Arquivar',
          ),
          SlidableAction(
            onPressed: (context) {
              // TODO: Delete action
            },
            backgroundColor: AppTheme.errorColor,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Excluir',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Avatar with badge
                  badges.Badge(
                    showBadge: conversation.unreadCount > 0,
                    badgeContent: Text(
                      '${conversation.unreadCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    badgeStyle: badges.BadgeStyle(
                      badgeColor: AppTheme.errorColor,
                      padding: const EdgeInsets.all(6),
                    ),
                    position: badges.BadgePosition.topEnd(top: -4, end: -4),
                    child: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor,
                      radius: 28,
                      child: conversation.clientPhotoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                conversation.clientPhotoUrl!,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _buildInitials(),
                              ),
                            )
                          : _buildInitials(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name and time
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                conversation.clientName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: conversation.unreadCount > 0
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (conversation.lastMessageAt != null)
                              Text(
                                Helpers.formatDate(conversation.lastMessageAt!),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                  fontWeight: conversation.unreadCount > 0
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        
                        // Last message and status
                        Row(
                          children: [
                            // Status indicator
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _getStatusColor(),
                              ),
                            ),
                            
                            // Last message
                            Expanded(
                              child: Text(
                                conversation.lastMessageText ?? 'Sem mensagens',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: conversation.unreadCount > 0
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                  color: conversation.unreadCount > 0
                                      ? AppTheme.textPrimary
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                            
                            // Bot status icon
                            if (conversation.isBotActive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.infoColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.smart_toy,
                                      size: 14,
                                      color: AppTheme.infoColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Bot',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.infoColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.2, end: 0),
    );
  }

  Widget _buildInitials() {
    return Text(
      Helpers.getInitials(conversation.clientName),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Color _getStatusColor() {
    switch (conversation.status) {
      case AppConstants.statusActive:
        return AppTheme.successColor;
      case AppConstants.statusPaused:
        return AppTheme.warningColor;
      case AppConstants.statusClosed:
        return AppTheme.textSecondary;
      case AppConstants.statusPending:
        return AppTheme.infoColor;
      default:
        return AppTheme.textSecondary;
    }
  }
}
