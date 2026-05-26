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
}