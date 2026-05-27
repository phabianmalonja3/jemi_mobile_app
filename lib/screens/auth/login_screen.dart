import 'package:flutter/material.dart';
import 'package:jemiapp/core/constants/app_constants.dart';
import 'package:jemiapp/core/services/api_service.dart';
import 'package:jemiapp/core/services/local_storage_service.dart';
import 'package:jemiapp/data/models/user_model.dart';
import 'package:jemiapp/theme/theme.dart';
import 'package:jemiapp/screens/home_screen.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // Tumeongeza hii kwa ajili ya FCM Token

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  final _storageService = LocalStorageService();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Load saved email if "Remember Me" was checked previously
  Future<void> _loadSavedEmail() async {
    try {
      if (!_storageService.isInitialized) {
        await _storageService.init();
      }
      
      final savedEmail = await _storageService.getSavedEmail();
      final rememberMe = await _storageService.getRememberMe();
      
      if (mounted && savedEmail != null && savedEmail.isNotEmpty && rememberMe) {
        setState(() {
          _emailController.text = savedEmail;
          _rememberMe = true;
        });
      }
    } catch (e) {
      print('Error loading saved email: $e');
    }
  }

  /// Kazi inayochukua FCM Token na kuisajili kwenye database ya Spring Boot
  Future<void> _sendFcmTokenToBackend() async {
    try {
      // 1. Chukua Token ya kifaa kutoka Firebase
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      
      if (fcmToken != null) {
        print('🚀 Tunasajili FCM Token kwenye Spring Boot: $fcmToken');
        
        // 2. Tuma token kwenye endpoint yako ya arifa
        // Kumbuka: Hakikisha AppConstants.fcmTokenEndpoint ipo, au badilisha hapa kuweka njia sahihi mfano: '/api/v1/users/fcm-token'
        await _apiService.dio.post(
          '/auth/fcm-token', // au AppConstants.fcmTokenEndpoint
          data: {
            'token': fcmToken,
            'deviceType': Theme.of(context).platform == TargetPlatform.iOS ? 'IOS' : 'ANDROID',
          },
        );
        print('✓ FCM Token imesajiliwa kikamilifu kwenye backend.');
      }
    } catch (e) {
      // Hapa tunaiweka kwenye print tu ili isizuie mtumiaji kuingia ndani ya app hata kama mtandao unasumbua kidogo upande wa token
      print('❌ Imeshindikana kutuma FCM Token kwenye Backend: $e');
    }
  }

  // LOGIC YA LOGIN
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await _apiService.dio.post(
          AppConstants.loginEndpoint,
          data: {
            'email': _emailController.text.trim(),
            'password': _passwordController.text,
          },
        );

        print('Login Response: ${response.data}');

        if (response.statusCode == 200 || response.statusCode == 201) {
          // Save auth data using LocalStorageService (Hapa JWT token inahifadhiwa pia)
          bool saved = await _storageService.saveAuthData(response.data);
          
          if (!saved) {
            throw Exception('Failed to save authentication data');
          }

          // **MUHIMU**: Kama ApiService yako inahitaji kupitishiwa Token upya baada ya login ili itengeneze Header za 'Authorization':
          // await _apiService.updateToken(response.data['token']); 

          // Baada ya kufanikiwa kuingia, tuma FCM Token sasa hivi backend
          await _sendFcmTokenToBackend();

          UserModel? user = await _storageService.getUser();
          print('Saved user: ${user?.fullName} - Role: ${user?.role}');
          
          if (_rememberMe) {
            await _storageService.saveRememberMe(
              true, 
              email: _emailController.text.trim()
            );
          } else {
            await _storageService.saveRememberMe(false);
          }

          if (!mounted) return;

          setState(() {
            _isLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login successful! Welcome back!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );

          // Navigate to Home Screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          throw Exception('Login failed with status: ${response.statusCode}');
        }
      } on DioException catch (e) {
        setState(() {
          _isLoading = false;
        });

        String errorMessage = _getErrorMessage(e);
        
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
  
  // Helper method to get user-friendly error messages
  String _getErrorMessage(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Connection failed. Please check your internet connection.';
    } else if (e.type == DioExceptionType.cancel) {
      return 'Request was cancelled.';
    } else if (e.response != null) {
      final responseData = e.response?.data;
      if (responseData is Map) {
        return responseData['message'] ?? 
               responseData['error'] ?? 
               'Email or password is incorrect!';
      }
      
      switch (e.response?.statusCode) {
        case 401:
          return 'Invalid email or password. Please try again.';
        case 403:
          return 'Account is locked or disabled. Contact support.';
        case 404:
          return 'Login service not found. Please try again later.';
        case 500:
          return 'Server error. Please try again later.';
        default:
          return 'Email or password is incorrect!';
      }
    }
    return 'Login failed. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SystemTheme.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            SystemTheme.primaryColor,
                            SystemTheme.primaryColor.withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Image.asset("lo")
                      //const Icon(
                      //   Icons.camera_alt_rounded,
                      //   color: Colors.white,
                      //   size: 40,
                      // ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: SystemTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in to continue to Jemi App',
                      style: TextStyle(
                        fontSize: 14,
                        color: SystemTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Email Address',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SystemTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Enter your email',
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: SystemTheme.textSecondary,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SystemTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: SystemTheme.textSecondary,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: SystemTheme.textSecondary,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                              activeColor: SystemTheme.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Text(
                              'Remember me',
                              style: TextStyle(
                                fontSize: 13,
                                color: SystemTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            _showForgotPasswordDialog(context);
                          },
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 13,
                              color: SystemTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SystemTheme.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                'Sign In',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            fontSize: 14,
                            color: SystemTheme.textSecondary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            _showSignUpDialog(context);
                          },
                          child: Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: SystemTheme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your email address and we\'ll send you a link to reset your password.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: 'Email address',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.isNotEmpty) {
                Navigator.pop(context);
                await _sendPasswordResetEmail(emailController.text);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: SystemTheme.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _sendPasswordResetEmail(String email) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Password reset link sent to $email'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSignUpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Create Account'),
        content: const Text(
          'Sign up feature is coming soon! Please check back later.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}