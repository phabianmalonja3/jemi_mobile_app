import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jemiapp/core/services/api_service.dart';
import 'package:jemiapp/core/services/local_storage_service.dart';
import 'package:jemiapp/providers/bookings_provider.dart';
import 'package:jemiapp/providers/navigation_provider.dart';
import 'package:provider/provider.dart';
import 'package:jemiapp/theme/app_theme.dart';
import 'package:jemiapp/screens/splash_screen.dart';
import 'package:jemiapp/core/constants/app_constants.dart';

void main() async {
  try {
    // 1. Ensure Flutter binding is initialized
    WidgetsFlutterBinding.ensureInitialized();
    
    // 2. Set default system UI overlay style (will be overridden by screens)
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // Default white icons
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    
    // 3. Initialize services
    await ApiService().init();
    print('✓ API Service initialized');
    
    final storageService = LocalStorageService();
    await storageService.init();
    print('✓ Storage Service initialized');
    
    await storageService.printDebugInfo();
    
    // 4. Run app
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => NavigationProvider()),
          ChangeNotifierProvider(create: (_) => BookingsProvider()),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e) {
    print('❌ Error initializing app: $e');
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}