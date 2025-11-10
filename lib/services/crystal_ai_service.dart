
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistercheck/plugins/network_provider.dart';
import 'package:sistercheck/plugins/app_provider.dart';

class CrystalAIMessage {
  final String id;
  final String message;
  final String response;
  final String messageType; // 'user' or 'crystal'
  final DateTime timestamp;
  final String sessionId;

  CrystalAIMessage({
    required this.id,
    required this.message,
    required this.response,
    required this.messageType,
    required this.timestamp,
    required this.sessionId,
  });

  factory CrystalAIMessage.fromJson(Map<String, dynamic> json) {
    return CrystalAIMessage(
      id: json['_id'] ?? '',
      message: json['message'] ?? '',
      response: json['response'] ?? '',
      messageType: json['messageType'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      sessionId: json['sessionId'] ?? '',
    );
  }
}

class CrystalAISession {
  final String id;
  final String sessionId;
  final String title;
  final String lastMessage;
  final int messageCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  CrystalAISession({
    required this.id,
    required this.sessionId,
    required this.title,
    required this.lastMessage,
    required this.messageCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CrystalAISession.fromJson(Map<String, dynamic> json) {
    return CrystalAISession(
      id: json['_id'] ?? '',
      sessionId: json['sessionId'] ?? '',
      title: json['title'] ?? '',
      lastMessage: json['lastMessage'] ?? '',
      messageCount: json['messageCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class CrystalAIService {
  final NetworkProvider _networkProvider;
  final AppNotifier _appNotifier;

  CrystalAIService(this._networkProvider, this._appNotifier);

  /// Send a message to Crystal AI and get response
  Future<Map<String, dynamic>> sendMessage({
    required String message,
    String? sessionId,
  }) async {
    try {
      // Check if user is authenticated
      if (!_appNotifier.state.isAuthenticated) {
        return {
          'success': false,
          'message': 'Please login to use Crystal AI',
        };
      }

      final response = await _networkProvider.submit(
        method: HttpMethod.post,
        path: '/crystal-ai/talk',
        body: {
          'message': message,
          if (sessionId != null) 'sessionId': sessionId,
        },
      );

      if (response.success && response.data != null) {
        return {
          'success': true,
          'response': response.data!['response'] ?? 'I\'m sorry, I couldn\'t generate a response.',
          'sessionId': response.data!['sessionId'],
          'sessionTitle': response.data!['sessionTitle'],
        };
      } else {
        return {
          'success': false,
          'message': response.message ?? 'Failed to get response from Crystal AI',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error communicating with Crystal AI: $e',
      };
    }
  }

  /// Get all chat sessions for the user
  Future<List<CrystalAISession>> getSessions() async {
    try {
      // Check if user is authenticated
      if (!_appNotifier.state.isAuthenticated) {
        throw Exception('Please login to view chat sessions');
      }

      final response = await _networkProvider.get('/crystal-ai/sessions');

      if (response.success && response.data != null) {
        final sessionsData = response.data!['sessions'] as List;
        return sessionsData
            .map((session) => CrystalAISession.fromJson(session))
            .toList();
      } else {
        throw Exception(response.message ?? 'Failed to get sessions');
      }
    } catch (e) {
      throw Exception('Error getting sessions: $e');
    }
  }

  /// Get a session with its messages
  Future<Map<String, dynamic>> getSessionWithMessages(String sessionId) async {
    try {
      // Check if user is authenticated
      if (!_appNotifier.state.isAuthenticated) {
        throw Exception('Please login to view chat sessions');
      }

      final response = await _networkProvider.get('/crystal-ai/sessions/$sessionId');

      if (response.success && response.data != null) {
        final session = CrystalAISession.fromJson(response.data!['session']);
        final messagesData = response.data!['messages'] as List;
        final messages = messagesData
            .map((message) => CrystalAIMessage.fromJson(message))
            .toList();

        return {
          'session': session,
          'messages': messages,
        };
      } else {
        throw Exception(response.message ?? 'Failed to get session');
      }
    } catch (e) {
      throw Exception('Error getting session: $e');
    }
  }

  /// Delete a session and its messages
  Future<bool> deleteSession(String sessionId) async {
    try {
      // Check if user is authenticated
      if (!_appNotifier.state.isAuthenticated) {
        throw Exception('Please login to delete chat sessions');
      }

      final response = await _networkProvider.submit(
        method: HttpMethod.delete,
        path: '/crystal-ai/sessions/$sessionId',
      );

      return response.success;
    } catch (e) {
      throw Exception('Error deleting session: $e');
    }
  }
}

// Provider for CrystalAIService
final crystalAIServiceProvider = Provider<CrystalAIService>((ref) {
  final network = ref.watch(networkProvider);
  final appNotifier = ref.watch(appNotifierProvider.notifier);
  return CrystalAIService(network, appNotifier);
});

// Provider for chat sessions
final chatSessionsProvider = FutureProvider<List<CrystalAISession>>((ref) async {
  final service = ref.watch(crystalAIServiceProvider);
  return await service.getSessions();
});

// Provider for specific session with messages
final sessionWithMessagesProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, sessionId) async {
  final service = ref.watch(crystalAIServiceProvider);
  return await service.getSessionWithMessages(sessionId);
}); 