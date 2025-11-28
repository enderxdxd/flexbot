import 'package:flutter/material.dart';

class AppConstants {
  // API Configuration
  static const String baseUrl = 'YOUR_BACKEND_URL'; // Configure no .env
  static const int apiTimeout = 30000; // 30 segundos
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String conversationsCollection = 'conversations';
  static const String messagesCollection = 'messages';
  static const String botFlowsCollection = 'botFlows';
  static const String companiesCollection = 'companies';
  static const String analyticsCollection = 'analytics';
  static const String scheduledMessagesCollection = 'scheduledMessages';
  
  // User Roles
  static const String roleAdmin = 'admin';
  static const String roleSupervisor = 'supervisor';
  static const String roleOperator = 'operator';
  
  // Conversation Status
  static const String statusActive = 'active';
  static const String statusPaused = 'paused';
  static const String statusClosed = 'closed';
  static const String statusPending = 'pending';
  
  // Message Types
  static const String messageTypeText = 'text';
  static const String messageTypeImage = 'image';
  static const String messageTypeVideo = 'video';
  static const String messageTypeAudio = 'audio';
  static const String messageTypeDocument = 'document';
  
  // Pagination
  static const int conversationsPageSize = 20;
  static const int messagesPageSize = 50;
  
  // Colors
  static const Color primaryColor = Color(0xFF075E54);
  static const Color accentColor = Color(0xFF25D366);
  static const Color botMessageColor = Color(0xFFDCF8C6);
  static const Color userMessageColor = Color(0xFFFFFFFF);
  static const Color backgroundColor = Color(0xFFECE5DD);
  
  // Notification Channels
  static const String notificationChannelId = 'chatbotflex_messages';
  static const String notificationChannelName = 'Mensagens';
  static const String notificationChannelDescription = 'Notificações de novas mensagens';
}

class AppStrings {
  // Auth
  static const String appName = 'ChatBotFlex';
  static const String login = 'Entrar';
  static const String logout = 'Sair';
  static const String email = 'E-mail';
  static const String password = 'Senha';
  static const String forgotPassword = 'Esqueceu a senha?';
  static const String resetPassword = 'Redefinir Senha';
  
  // Conversations
  static const String conversations = 'Conversas';
  static const String allConversations = 'Todas';
  static const String waitingConversations = 'Aguardando';
  static const String activeConversations = 'Ativas';
  static const String closedConversations = 'Encerradas';
  static const String searchConversations = 'Buscar conversas...';
  
  // Chat
  static const String typeMessage = 'Digite uma mensagem...';
  static const String takeConversation = 'Assumir Conversa';
  static const String transferConversation = 'Transferir';
  static const String pauseConversation = 'Pausar';
  static const String resumeConversation = 'Retomar';
  static const String archiveConversation = 'Arquivar';
  static const String markAsUnread = 'Marcar como não lida';
  static const String quickReplies = 'Respostas Rápidas';
  static const String toggleBot = 'Ativar/Desativar Bot';
  
  // Profile
  static const String profile = 'Perfil';
  static const String changePassword = 'Alterar Senha';
  static const String notifications = 'Notificações';
  static const String settings = 'Configurações';
  static const String darkMode = 'Modo Escuro';
  static const String language = 'Idioma';
  
  // Status
  static const String online = 'Online';
  static const String offline = 'Offline';
  static const String typing = 'digitando...';
  
  // Errors
  static const String errorGeneric = 'Ocorreu um erro. Tente novamente.';
  static const String errorNetwork = 'Erro de conexão. Verifique sua internet.';
  static const String errorAuth = 'Erro de autenticação. Faça login novamente.';
  static const String errorPermission = 'Você não tem permissão para esta ação.';
}
