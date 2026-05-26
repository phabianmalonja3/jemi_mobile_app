// lib/core/services/local_storage_service.dart
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jemiapp/data/models/user_model.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );
  
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      // Test if secure storage is working
      await _secureStorage.containsKey(key: 'test');
      _isInitialized = true;
      print('✓ LocalStorageService initialized with FlutterSecureStorage');
    } catch (e) {
      print('✗ Failed to initialize: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  bool get isInitialized => _isInitialized;
  
  FlutterSecureStorage get secureStorage => _secureStorage;

  // --- AUTH DATA MANAGEMENT ---
  Future<bool> saveAuthData(Map<String, dynamic> loginResponse) async {
    print('=== saveAuthData ===');
    
    if (!_isInitialized) await init();
    
    try {
      final token = loginResponse['token'] as String?;
      if (token == null) {
        print('❌ No token found');
        return false;
      }
      
      // Save token
      await _secureStorage.write(key: 'auth_token', value: token);
      print('✓ Token saved');
      
      // Save user details as JSON
      final userMap = loginResponse['user'] as Map<String, dynamic>;
      final userJson = jsonEncode({
        'id': userMap['id'],
        'email': userMap['email'],
        'name': userMap['name'],
        'role': userMap['role'],
      });
      await _secureStorage.write(key: 'user_data', value: userJson);
      
      print('✓ User saved: ${userMap['name']} (${userMap['role']})');
      
      return true;
    } catch (e) {
      print('❌ Error saving auth data: $e');
      return false;
    }
  }
  
  // --- TOKEN MANAGEMENT ---
  Future<bool> saveToken(String token) async {
    if (!_isInitialized) await init();
    
    try {
      await _secureStorage.write(key: 'auth_token', value: token);
      return true;
    } catch (e) {
      print('Error saving token: $e');
      return false;
    }
  }

  Future<String?> getToken() async {
    if (!_isInitialized) await init();
    
    try {
      return await _secureStorage.read(key: 'auth_token');
    } catch (e) {
      print('Error getting token: $e');
      return null;
    }
  }

  // --- USER DATA MANAGEMENT ---
  Future<bool> saveUser(UserModel user) async {
    if (!_isInitialized) await init();
    
    try {
      final userJson = jsonEncode({
        'id': user.id,
        'email': user.email,
        'name': user.name,
        'role': user.role,
      });
      await _secureStorage.write(key: 'user_data', value: userJson);
      return true;
    } catch (e) {
      print('Error saving user: $e');
      return false;
    }
  }

  Future<UserModel?> getUser() async {
    if (!_isInitialized) await init();
    
    try {
      final userJson = await _secureStorage.read(key: 'user_data');
      if (userJson == null) return null;
      
      final Map<String, dynamic> userData = jsonDecode(userJson);
      final token = await getToken();
      
      return UserModel(
        id: userData['id'] as String,
        email: userData['email'] as String,
        name: userData['name'] as String,
        role: userData['role'] as String,
        token: token,
      );
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }
  
  // Quick access methods
  Future<String?> getUserId() async {
    final user = await getUser();
    return user?.id;
  }
  
  Future<String?> getUserEmail() async {
    final user = await getUser();
    return user?.email;
  }
  
  Future<String?> getUserName() async {
    final user = await getUser();
    return user?.name;
  }
  
  Future<String?> getUserRole() async {
    final user = await getUser();
    return user?.role;
  }
  
  // --- REMEMBER ME ---
  Future<bool> saveRememberMe(bool value, {String? email}) async {
    if (!_isInitialized) await init();
    
    try {
      await _secureStorage.write(key: 'remember_me', value: value.toString());
      if (value && email != null) {
        await _secureStorage.write(key: 'saved_email', value: email);
      } else if (!value) {
        await _secureStorage.delete(key: 'saved_email');
      }
      return true;
    } catch (e) {
      print('Error saving remember me: $e');
      return false;
    }
  }
  
  Future<bool> getRememberMe() async {
    if (!_isInitialized) await init();
    
    try {
      final value = await _secureStorage.read(key: 'remember_me');
      return value == 'true';
    } catch (e) {
      return false;
    }
  }
  
  Future<String?> getSavedEmail() async {
    if (!_isInitialized) await init();
    
    try {
      return await _secureStorage.read(key: 'saved_email');
    } catch (e) {
      return null;
    }
  }
  
  // --- ONBOARDING STATUS ---
  Future<bool> hasSeenOnboarding() async {
    if (!_isInitialized) await init();
    
    try {
      final value = await _secureStorage.read(key: 'has_seen_onboarding');
      return value == 'true';
    } catch (e) {
      return false;
    }
  }
  
  Future<void> setOnboardingSeen() async {
    if (!_isInitialized) await init();
    await _secureStorage.write(key: 'has_seen_onboarding', value: 'true');
    print('✓ Onboarding marked as seen');
  }
  
  // --- HELPER METHODS ---
  Future<bool> isLoggedIn() async {
    if (!_isInitialized) await init();
    
    final token = await getToken();
    final user = await getUser();
    final isLoggedIn = token != null && user != null;
    return isLoggedIn;
  }
  
  Future<bool> hasRole(String role) async {
    final userRole = await getUserRole();
    return userRole == role;
  }
  
  Future<bool> get isPhotographer async => await hasRole('PHOTOGRAPHER');
  Future<bool> get isClient async => await hasRole('CLIENT');
  Future<bool> get isAdmin async => await hasRole('ADMIN');

  // --- UPDATE USER ---
  Future<bool> updateUser({
    String? id,
    String? email,
    String? name,
    String? role,
  }) async {
    final currentUser = await getUser();
    if (currentUser == null) return false;
    
    try {
      final updatedUser = UserModel(
        id: id ?? currentUser.id,
        email: email ?? currentUser.email,
        name: name ?? currentUser.name,
        role: role ?? currentUser.role,
        token: currentUser.token,
      );
      
      return await saveUser(updatedUser);
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // --- CLEAR DATA (LOGOUT) ---
  Future<bool> clearAuth() async {
    if (!_isInitialized) await init();
    
    try {
      await _secureStorage.delete(key: 'auth_token');
      await _secureStorage.delete(key: 'user_data');
      print('✓ Auth data cleared');
      return true;
    } catch (e) {
      print('Error clearing auth: $e');
      return false;
    }
  }
  
  // Complete clear (including settings)
  Future<bool> clearAll() async {
    if (!_isInitialized) await init();
    
    try {
      await _secureStorage.deleteAll();
      print('✓ All storage cleared');
      return true;
    } catch (e) {
      print('Error clearing all: $e');
      return false;
    }
  }
  
  // --- DEBUG ---
  Future<void> printDebugInfo() async {
    if (!_isInitialized) await init();
    
    print('\n=== LocalStorageService Debug ===');
    print('Initialized: $_isInitialized');
    print('Has Token: ${await getToken() != null}');
    print('Has User: ${await getUser() != null}');
    print('Is Logged In: ${await isLoggedIn()}');
    print('Remember Me: ${await getRememberMe()}');
    print('Saved Email: ${await getSavedEmail()}');
    print('Onboarding Seen: ${await hasSeenOnboarding()}');
    
    final user = await getUser();
    if (user != null) {
      print('User: ${user.name} (${user.role})');
      print('Email: ${user.email}');
      print('ID: ${user.id}');
    }
    print('================================\n');
  }
}