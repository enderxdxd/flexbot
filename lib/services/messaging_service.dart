import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_service.dart';

class MessagingService {
  final Dio _dio = Dio();
  final AuthService _authService = AuthService();

  MessagingService() {
    _dio.options.baseUrl = dotenv.env['BACKEND_URL'] ?? 'http://localhost:3000';
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    // Add interceptor for authentication
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _authService.getIdToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        print('API Error: ${error.message}');
        return handler.next(error);
      },
    ));
  }

  // Send message via backend API
  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String content,
    required String senderId,
    String type = 'text',
    String? mediaUrl,
  }) async {
    try {
      final url = '/api/conversations/$conversationId/messages';
      print('📤 Sending message to: ${_dio.options.baseUrl}$url');
      
      final response = await _dio.post(
        url,
        data: {
          'content': content,
          'type': type,
          'isFromBot': false,
          'senderId': senderId,
          'timestamp': DateTime.now().toIso8601String(),
          'mediaUrl': mediaUrl,
        },
      );

      print('✅ Message sent successfully: ${response.statusCode}');
      return response.data;
    } on DioException catch (e) {
      print('❌ Error sending message: ${e.response?.statusCode} - ${e.message}');
      print('   URL: ${e.requestOptions.uri}');
      throw Exception('Erro ao enviar mensagem: ${e.message}');
    }
  }

  // Upload media file
  Future<String> uploadMedia(String filePath, String fileName) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dio.post(
        '/api/upload',
        data: formData,
      );

      return response.data['url'];
    } on DioException catch (e) {
      throw Exception('Erro ao fazer upload: ${e.message}');
    }
  }

  // Get quick replies templates
  Future<List<Map<String, dynamic>>> getQuickReplies(String companyId) async {
    try {
      final response = await _dio.get('/api/quick-replies/$companyId');
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      print('Error getting quick replies: ${e.message}');
      return [];
    }
  }
}
