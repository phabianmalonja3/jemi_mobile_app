// // lib/providers/auth_provider.dart (Extended with more features)

// import 'package:flutter/material.dart';
// import 'package:jemiapp/data/models/user_model.dart';
// import 'package:jemiapp/data/repositories/auth_repository.dart';

// class AuthProvider extends ChangeNotifier {
//   final AuthRepository _authRepository;
  
//   UserModel? _currentUser;
//   bool _isLoading = false;
//   String? _errorMessage;
//   bool _isEmailVerified = false;
  
//   AuthProvider({required AuthRepository authRepository})
//       : _authRepository = authRepository;
  
//   // Getters
//   UserModel? get currentUser => _currentUser;
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   bool get isAuthenticated => _currentUser != null;
//   String? get userToken => _currentUser?.token;
//   bool get isEmailVerified => _isEmailVerified;
//   String get userFullName => _currentUser?.fullName ?? '';
//   String getUserInitials() => _currentUser?.initials ?? '';
  
//   // Initialize
//   Future<void> init() async {
//     _currentUser = _authRepository.getCurrentUser();
//     // _isEmailVerified = _currentUser?.emailVerified ?? false;
//     notifyListeners();
//   }
  
//   // Login
//   Future<bool> login(String email, String password, bool rememberMe) async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       _currentUser = await _authRepository.login(email, password, rememberMe);
//       // _isEmailVerified = _currentUser?.emailVerified ?? false;
//       _setLoading(false);
//       notifyListeners();
//       return true;
//     } on Exception catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Register
//   Future<bool> register(Map<String, dynamic> userData) async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       _currentUser = await _authRepository.register(userData);
//       _isEmailVerified = false;
//       _setLoading(false);
//       notifyListeners();
//       return true;
//     } on Exception catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Forgot Password
//   Future<bool> forgotPassword(String email) async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       final result = await _authRepository.forgotPassword(email);
//       _setLoading(false);
//       return result;
//     } on Exception catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Resend verification email
//   Future<bool> resendVerificationEmail() async {
//     if (_currentUser == null) return false;
    
//     _setLoading(true);
//     _clearError();
    
//     try {
//       // TODO: Implement resend verification API
//       await Future.delayed(const Duration(seconds: 1));
//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Change password
//   Future<bool> changePassword(String currentPassword, String newPassword) async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       // TODO: Implement change password API
//       await Future.delayed(const Duration(seconds: 1));
//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Update profile
//   Future<bool> updateProfile({
//     String? firstName,
//     String? lastName,
//     String? phoneNumber,
//     String? profileImage,
//   }) async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       final userData = {
//         if (firstName != null) 'firstName': firstName,
//         if (lastName != null) 'lastName': lastName,
//         if (phoneNumber != null) 'phoneNumber': phoneNumber,
//         if (profileImage != null) 'profileImage': profileImage,
//       };
      
//       // TODO: Implement update profile API
//       if (_currentUser != null) {
//         _currentUser = UserModel(
//           id: _currentUser!.id,
//           email: _currentUser!.email,
//           firstName: firstName ?? _currentUser!.firstName,
//           lastName: lastName ?? _currentUser!.lastName,
//           // phoneNumber: phoneNumber ?? _currentUser!.phoneNumber,
//           // profileImage: profileImage ?? _currentUser!.profileImage,
//           token: _currentUser!.token,
//           // emailVerified: _currentUser!.emailVerified,
//         );
//         await _authRepository.storage.saveUser(_currentUser!);
//         notifyListeners();
//       }
//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Upload profile image
//   Future<String?> uploadProfileImage(String imagePath) async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       // TODO: Implement image upload API
//       await Future.delayed(const Duration(seconds: 2));
//       final imageUrl = 'https://example.com/profile.jpg';
//       _setLoading(false);
//       return imageUrl;
//     } catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return null;
//     }
//   }
  
//   // Delete account
//   Future<bool> deleteAccount() async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       // TODO: Implement delete account API
//       await Future.delayed(const Duration(seconds: 1));
//       await _authRepository.logout();
//       _currentUser = null;
//       _setLoading(false);
//       notifyListeners();
//       return true;
//     } catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Social login
//   Future<bool> socialLogin(String provider, String token) async {
//     _setLoading(true);
//     _clearError();
    
//     try {
//       // TODO: Implement social login API
//       await Future.delayed(const Duration(seconds: 1));
//       _currentUser = UserModel(
//         id: 'social_1',
//         email: 'user@example.com',
//         firstName: 'Social',
//         lastName: 'User',
//         token: 'social_token',
//       );
//       _setLoading(false);
//       notifyListeners();
//       return true;
//     } catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//       return false;
//     }
//   }
  
//   // Get saved email
//   String? getSavedEmail() {
//     return _authRepository.getUserEmail();
//   }
  
//   // Logout
//   Future<void> logout() async {
//     _setLoading(true);
//     await _authRepository.logout();
//     _currentUser = null;
//     _isEmailVerified = false;
//     _setLoading(false);
//     notifyListeners();
//   }
  
//   // Clear error
//   void clearError() {
//     _clearError();
//   }
  
//   // Refresh user data from server
//   Future<void> refreshUserData() async {
//     if (_currentUser == null) return;
    
//     _setLoading(true);
//     try {
//       // TODO: Implement get user profile API
//       await Future.delayed(const Duration(seconds: 1));
//       _setLoading(false);
//     } catch (e) {
//       _setError(_getErrorMessage(e));
//       _setLoading(false);
//     }
//   }
  
//   // Error message helper
//   String _getErrorMessage(Exception e) {
//     final message = e.toString().replaceFirst('Exception: ', '');
    
//     // Map common error messages
//     if (message.contains('email')) {
//       return 'Invalid email address';
//     } else if (message.contains('password')) {
//       return 'Invalid password';
//     } else if (message.contains('network')) {
//       return 'Network error. Check your connection';
//     } else if (message.contains('timeout')) {
//       return 'Request timeout. Please try again';
//     }
    
//     return message;
//   }
  
//   // Helpers
//   void _setLoading(bool loading) {
//     _isLoading = loading;
//     notifyListeners();
//   }
  
//   void _setError(String error) {
//     _errorMessage = error;
//     notifyListeners();
//   }
  
//   void _clearError() {
//     _errorMessage = null;
//     notifyListeners();
//   }
// }