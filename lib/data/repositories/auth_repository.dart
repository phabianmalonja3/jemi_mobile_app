// import 'package:jemiapp/data/datasources/auth_remote_datasource.dart';
// import 'package:jemiapp/data/models/user_model.dart';
// import 'package:jemiapp/core/utils/storage_helper.dart';
// import 'package:jemiapp/core/network/dio_client.dart';

// class AuthRepository {
//   final AuthRemoteDataSource _remoteDataSource;
//   final StorageHelper _storage;
  
//   AuthRepository({
//     required AuthRemoteDataSource remoteDataSource,
//     required StorageHelper storage,
//   }) : _remoteDataSource = remoteDataSource,
//        _storage = storage;
  
//   // Get storage instance for external access
//   StorageHelper get storage => _storage;
  
//   // Login user
//   Future<UserModel> login(String email, String password, bool rememberMe) async {
//     try {
//       final user = await _remoteDataSource.login(email, password);
      
//       // Save token if exists
//       if (user.token != null && user.token!.isNotEmpty) {
//         await _storage.saveToken(user.token!);
//         // Set token in DioClient for future requests
//         DioClient().setAuthToken(user.token!);
//       }
      
//       // Save user data
//       await _storage.saveUser(user);
      
//       // Save remember me preference
//       await _storage.setRememberMe(rememberMe);
      
//       // Save email if remember me is true
//       if (rememberMe) {
//         await _storage.saveUserEmail(email);
//       }
      
//       return user;
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Register new user
//   Future<UserModel> register(Map<String, dynamic> userData) async {
//     try {
//       final user = await _remoteDataSource.register(userData);
      
//       // Save token if exists
//       if (user.token != null && user.token!.isNotEmpty) {
//         await _storage.saveToken(user.token!);
//         DioClient().setAuthToken(user.token!);
//       }
      
//       // Save user data
//       await _storage.saveUser(user);
      
//       return user;
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Forgot password - send reset link
//   Future<bool> forgotPassword(String email) async {
//     try {
//       return await _remoteDataSource.forgotPassword(email);
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Reset password with token
//   Future<bool> resetPassword(String token, String newPassword) async {
//     try {
//       // TODO: Implement reset password API call
//       // final result = await _remoteDataSource.resetPassword(token, newPassword);
//       await Future.delayed(const Duration(seconds: 1));
//       return true;
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Change password (when logged in)
//   Future<bool> changePassword(String currentPassword, String newPassword) async {
//     try {
//       // TODO: Implement change password API call
//       await Future.delayed(const Duration(seconds: 1));
//       return true;
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Update user profile
//   Future<UserModel> updateProfile(Map<String, dynamic> userData) async {
//     try {
//       // TODO: Implement update profile API call
//       // final user = await _remoteDataSource.updateProfile(userData);
      
//       // For now, update local user only
//       final currentUser = _storage.getUser();
//       if (currentUser != null) {
//         final updatedUser = UserModel(
//           id: currentUser.id,
//           email: userData['email'] ?? currentUser.email,
//           firstName: userData['firstName'] ?? currentUser.firstName,
//           lastName: userData['lastName'] ?? currentUser.lastName,
//           token: currentUser.token,
//           phoneNumber: userData['phoneNumber'] ?? currentUser.phoneNumber,
//           profileImage: userData['profileImage'] ?? currentUser.profileImage,
//         );
//         await _storage.saveUser(updatedUser);
//         return updatedUser;
//       }
//       throw Exception('User not found');
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Upload profile image
//   Future<String> uploadProfileImage(String imagePath) async {
//     try {
//       // TODO: Implement image upload API call
//       await Future.delayed(const Duration(seconds: 2));
//       return 'https://example.com/profile_image.jpg';
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Get current user from storage
//   UserModel? getCurrentUser() {
//     return _storage.getUser();
//   }
  
//   // Get saved email (for remember me)
//   String? getUserEmail() {
//     return _storage.getUserEmail();
//   }
  
//   // Check if user is logged in
//   bool isLoggedIn() {
//     return _storage.isLoggedIn();
//   }
  
//   // Get auth token
//   String? getAuthToken() {
//     return _storage.getToken();
//   }
  
//   // Refresh token (if expired)
//   Future<bool> refreshToken() async {
//     try {
//       // TODO: Implement token refresh API call
//       // final newToken = await _remoteDataSource.refreshToken();
//       // await _storage.saveToken(newToken);
//       // DioClient().setAuthToken(newToken);
//       await Future.delayed(const Duration(seconds: 1));
//       return true;
//     } catch (e) {
//       return false;
//     }
//   }
  
//   // Verify email
//   Future<bool> verifyEmail(String verificationCode) async {
//     try {
//       // TODO: Implement email verification API call
//       await Future.delayed(const Duration(seconds: 1));
//       return true;
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Resend verification email
//   Future<bool> resendVerificationEmail() async {
//     try {
//       // TODO: Implement resend verification API call
//       await Future.delayed(const Duration(seconds: 1));
//       return true;
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Social login (Google, Apple, Facebook)
//   Future<UserModel> socialLogin(String provider, String accessToken) async {
//     try {
//       // TODO: Implement social login API call
//       final user = UserModel(
//         id: 'social_${DateTime.now().millisecondsSinceEpoch}',
//         email: 'user@example.com',
//         firstName: 'Social',
//         lastName: 'User',
//         token: 'social_token_${DateTime.now().millisecondsSinceEpoch}',
//       );
      
//       if (user.token != null) {
//         await _storage.saveToken(user.token!);
//         DioClient().setAuthToken(user.token!);
//       }
//       await _storage.saveUser(user);
      
//       return user;
//     } catch (e) {
//       rethrow;
//     }
//   }
  
//   // Logout user
//   Future<void> logout() async {
//     try {
//       // Optional: Call logout API to invalidate token on server
//       // await _remoteDataSource.logout();
      
//       // Clear local storage
//       await _storage.clearAll();
      
//       // Remove token from DioClient
//       DioClient().removeAuthToken();
//     } catch (e) {
//       // Even if API fails, clear local data
//       await _storage.clearAll();
//       DioClient().removeAuthToken();
//       rethrow;
//     }
//   }
  
//   // Delete user account permanently
//   Future<bool> deleteAccount() async {
//     try {
//       // TODO: Implement delete account API call
//       await Future.delayed(const Duration(seconds: 1));
//       await _storage.clearAll();
//       DioClient().removeAuthToken();
//       return true;
//     } catch (e) {
//       rethrow;
//     }
//   }
// }