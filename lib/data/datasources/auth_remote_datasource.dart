// lib/data/datasources/auth_remote_datasource.dart

import 'package:dio/dio.dart';
import 'package:jemiapp/core/constants/app_constants.dart';
import 'package:jemiapp/core/network/dio_client.dart';
import 'package:jemiapp/data/models/user_model.dart';

class AuthRemoteDataSource {
  final DioClient dioClient;
  
  AuthRemoteDataSource({required this.dioClient});
  
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await dioClient.dio.post(
        AppConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        
        // Adjust based on your backend response structure
        if (data['user'] != null) {
          return UserModel.fromJson(data['user']);
        } else if (data['data'] != null) {
          return UserModel.fromJson(data['data']);
        } else {
          return UserModel.fromJson(data);
        }
      } else {
        throw _handleError(response);
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      rethrow;
    }
  }

  
  
  // Future<UserModel> register(Map<String, dynamic> userData) async {
  //   try {
  //     final response = await dioClient.dio.post(
  //       AppConstants.registerEndpoint,
  //       data: userData,
  //     );
      
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       final data = response.data;
        
  //       if (data['user'] != null) {
  //         return UserModel.fromJson(data['user']);
  //       } else if (data['data'] != null) {
  //         return UserModel.fromJson(data['data']);
  //       } else {
  //         return UserModel.fromJson(data);
  //       }
  //     } else {
  //       throw _handleError(response);
  //     }
  //   } on DioException catch (e) {
  //     throw _handleDioError(e);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
  
  // Future<bool> forgotPassword(String email) async {
  //   try {
  //     final response = await dioClient.dio.post(
  //       AppConstants.forgotPasswordEndpoint,
  //       data: {'email': email},
  //     );
      
  //     return response.statusCode == 200 || response.statusCode == 201;
  //   } on DioException catch (e) {
  //     throw _handleDioError(e);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
  
  String _handleError(Response response) {
    try {
      final data = response.data;
      return data['message'] ?? data['error'] ?? 'Something went wrong';
    } catch (e) {
      return 'Network error. Please try again.';
    }
  }
  
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please try again.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. Please try again.';
      case DioExceptionType.badResponse:
        return _handleError(error.response!);
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}