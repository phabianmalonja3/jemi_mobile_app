// lib/core/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:jemiapp/core/constants/app_constants.dart';
import 'package:jemiapp/core/services/local_storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio dio;
  bool _isInitialized = false;

  // Make this return Future<void>
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      dio = Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      // Add interceptor for logging
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            print('🚀 Request: ${options.method} ${options.path}');
            print('📦 Data: ${options.data}');
            return handler.next(options);
          },
          onResponse: (response, handler) {
            print('✅ Response: ${response.statusCode}');
            return handler.next(response);
          },
          onError: (error, handler) {
            print('❌ Error: ${error.message}');
            return handler.next(error);
          },
        ),
      );
      
      // Add auth interceptor to automatically add token to requests
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            // Add token to headers if available
            final storage = LocalStorageService();
            final token = await storage.getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            return handler.next(options);
          },
        ),
      );
      
      _isInitialized = true;
      print('✓ API Service initialized successfully');
    } catch (e) {
      print('✗ Failed to initialize API Service: $e');
      rethrow;
    }
  }

  bool get isInitialized => _isInitialized;
  
  // =============== ADD THESE METHODS ===============
  
  /// POST request
  Future<Response> post(String endpoint, {Map<String, dynamic>? data}) async {
    if (!_isInitialized) await init();
    try {
      final response = await dio.post(endpoint, data: data);
      return response;
    } catch (e) {
      print('❌ POST error to $endpoint: $e');
      rethrow;
    }
  }
  
  /// PUT request
  Future<Response> put(String endpoint, {Map<String, dynamic>? data}) async {
    if (!_isInitialized) await init();
    try {
      final response = await dio.put(endpoint, data: data);
      return response;
    } catch (e) {
      print('❌ PUT error to $endpoint: $e');
      rethrow;
    }
  }
  
  /// GET request
  Future<Response> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    if (!_isInitialized) await init();
    try {
      final response = await dio.get(endpoint, queryParameters: queryParams);
      return response;
    } catch (e) {
      print('❌ GET error to $endpoint: $e');
      rethrow;
    }
  }
  
  /// DELETE request
  Future<Response> delete(String endpoint) async {
    if (!_isInitialized) await init();
    try {
      final response = await dio.delete(endpoint);
      return response;
    } catch (e) {
      print('❌ DELETE error to $endpoint: $e');
      rethrow;
    }
  }
  
  // =============== EXISTING METHODS ===============
  
  // Helper method to update token after login
  Future<void> updateToken(String? token) async {
    if (!_isInitialized) await init();
    // Token will be automatically added by interceptor
    // No need to manually update dio options
  }
  
  // Helper method to clear auth on logout
  void clearAuth() {
    // Just for consistency, actual token removal handled by storage
  }
  
// lib/core/services/api_service.dart

/// Send FCM token to backend (specialized method)
Future<bool> sendFCMToken(String fcmToken) async {
  try {
    // Token ya authentication itaongezwa moja kwa moja na interceptor
    // Backend itatambua user kupitia hiyo token
    final response = await post(
      AppConstants.fcmEndpoint,
      data: {
        'fcmToken': fcmToken, // Tu token pekee, hakuna user_id
      },
    );
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      print('✅ FCM token sent to backend successfully');
      return true;
    } else {
      print('❌ Failed to send FCM token: ${response.statusCode}');
      return false;
    }
  } catch (e) {
    print('❌ Error sending FCM token: $e');
    return false;
  }
}

/// Delete FCM token from backend (on logout)
Future<bool> deleteFCMToken() async {
  try {
    // Backend itatambua user kupitia authentication token
    final response = await delete('/users/fcm-token');
    
    if (response.statusCode == 200) {
      print('✅ FCM token deleted from backend');
      return true;
    }
    return false;
  } catch (e) {
    print('❌ Error deleting FCM token: $e');
    return false;
  }
}

}