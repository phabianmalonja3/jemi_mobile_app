// lib/core/services/fcm_token_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';

class FCMTokenService {
  static FCMTokenService? _instance;
  static FCMTokenService get instance => _instance ??= FCMTokenService._();
  
  FCMTokenService._();
  
  String? _currentToken;
  
  /// Get and save FCM token
  Future<String?> getToken() async {
    try {
      _currentToken = await FirebaseMessaging.instance.getToken();
      print('📱 FCM Token: $_currentToken');
      
      // Save token to your backend
      await _saveTokenToBackend();
      
      // Listen for token refresh
      FirebaseMessaging.instance.onTokenRefresh.listen(_handleTokenRefresh);
      
      return _currentToken;
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      return null;
    }
  }
  
  /// Save token to backend API
  Future<void> _saveTokenToBackend() async {
    if (_currentToken == null) return;
    
    try {
      // TODO: Implement API call to save token
      // await ApiService().saveFCMToken(_currentToken!);
      print('💾 Saving FCM token to backend');
    } catch (e) {
      print('❌ Failed to save token: $e');
    }
  }
  
  /// Handle token refresh
  Future<void> _handleTokenRefresh(String newToken) async {
    print('🔄 FCM Token refreshed: $newToken');
    _currentToken = newToken;
    await _saveTokenToBackend();
  }
  
  /// Delete token (on logout)
  Future<void> deleteToken() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
      _currentToken = null;
      print('🗑️ FCM token deleted');
    } catch (e) {
      print('❌ Failed to delete token: $e');
    }
  }
}