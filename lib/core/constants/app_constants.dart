class AppConstants {
  static const String appName = 'Jemi App';
  static const String tagline = 'Your Photography Partner';
  
  // SharedPreferences Keys
  static const String keyUserToken = 'user_token';
  static const String keyRememberMe = 'remember_me';
  static const String keyUserEmail = 'user_email';

  static const Duration bannerDurration = Duration(seconds: 2);
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration animationDuration = Duration(milliseconds: 300);
  
  // API Endpoints (if using API)
  static const String baseUrl = 'http://172.20.10.2:8080/api/v0.1';
  static const String loginEndpoint = '/auth/login';
  static const String fcmEndpoint = '/auth/fcm-token';
  static const String bookingsEndpoint = '/bookings';
  static const String mybookings = '/bookings/me';
  static const String paymentsEndpoint = '/payments';
  static const String registerEndpoint = '/auth/register';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration sessionTimeout = Duration(minutes: 10);
  static const Duration tokenExpiryDuration = Duration(days: 7);
}