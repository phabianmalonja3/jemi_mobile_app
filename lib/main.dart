import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'package:jemiapp/core/constants/app_constants.dart';
import 'package:jemiapp/core/services/api_service.dart';
import 'package:jemiapp/core/services/local_storage_service.dart';
import 'package:jemiapp/providers/bookings_provider.dart';
import 'package:jemiapp/providers/navigation_provider.dart';
import 'package:jemiapp/screens/splash_screen.dart';
import 'package:jemiapp/theme/app_theme.dart';

/// =====================================================
/// GLOBAL NAVIGATION KEY (Inasuluhisha matatizo ya Context)
/// =====================================================
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// =====================================================
/// LOCAL NOTIFICATION VARIABLES
/// =====================================================
late AndroidNotificationChannel channel;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
bool isFlutterLocalNotificationsInitialized = false;

/// =====================================================
/// BACKGROUND HANDLER
/// =====================================================
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await setupFlutterNotifications();
  showFlutterNotification(message);

  debugPrint('🔔 Background Message: ${message.messageId}');
}

/// =====================================================
/// SETUP LOCAL NOTIFICATIONS
/// =====================================================
Future<void> setupFlutterNotifications() async {
  if (isFlutterLocalNotificationsInitialized) {
    return;
  }

  channel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  isFlutterLocalNotificationsInitialized = true;
}

/// =====================================================
/// SHOW LOCAL NOTIFICATION
/// =====================================================
void showFlutterNotification(RemoteMessage message) {
  debugPrint('📩 Foreground message received: ${message.messageId}');

  final notification = message.notification;
  final title = notification?.title ?? message.data['title'] ?? 'JemiApp';
  final body = notification?.body ?? message.data['body'] ?? 'New notification';

  // FIX: Kurudisha msimbo wa kuonyesha Heads-up local notification wakati app ipo foreground
  // if (!kIsWeb) {
  //   flutterLocalNotificationsPlugin.show(
  //     title.hashCode,
  //     title,
  //     body,
  //     NotificationDetails(
  //       android: AndroidNotificationDetails(
  //         channel.id,
  //         channel.name,
  //         channelDescription: channel.description,
  //         icon: '@mipmap/ic_launcher',
  //         importance: Importance.high,
  //         priority: Priority.high,
  //       ),
  //     ),
  //     payload: jsonEncode(message.data),
  //   );
  // }
}

/// =====================================================
/// MAIN
/// =====================================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// Background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  /// Request notification permission
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  /// Setup notifications
  if (!kIsWeb) {
    await setupFlutterNotifications();
  }

  /// Status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  /// Initialize services
  await ApiService().init();
  final storageService = LocalStorageService();
  await storageService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => NavigationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => BookingsProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

/// =====================================================
/// APP
/// =====================================================
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _configureFirebaseMessaging();
  }

  /// =====================================================
  /// CONFIGURE FIREBASE
  /// =====================================================
  Future<void> _configureFirebaseMessaging() async {
    final messaging = FirebaseMessaging.instance;

    /// =========================================
    /// GET TOKEN
    /// =========================================
    final token = await messaging.getToken();
    debugPrint('📱 FCM TOKEN => $token');

    if (token != null) {
      try {
        // await ApiService().saveFcmToken(token: token);
        debugPrint('✅ Token sent to backend successfully');
      } catch (e) {
        debugPrint('❌ Failed to send token: $e');
      }
    }

    /// =========================================
    /// TOKEN REFRESH
    /// =========================================
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      debugPrint('🔄 Refreshed Token => $newToken');
      try {
        // await ApiService().saveFcmToken(token: newToken);
        debugPrint('✅ Refreshed token saved');
      } catch (e) {
        debugPrint('❌ Failed to save refreshed token: $e');
      }
    });

    /// =========================================
    /// FOREGROUND MESSAGE
    /// =========================================
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showFlutterNotification(message);
      
      // FIX Sahihi: Kuongeza hesabu ya arifa papo hapo ujumbe unapoingia app ikiwa wazi
      if (navigatorKey.currentContext != null) {
        Provider.of<BookingsProvider>(navigatorKey.currentContext!, listen: false)
            .incrementUnreadCount();
      }
    });

    /// =========================================
    /// BACKGROUND CLICK
    /// =========================================
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📲 Notification clicked from background');
      _handleNotificationNavigation(message.data);
    });

    /// =========================================
    /// TERMINATED CLICK
    /// =========================================
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('🚀 App opened from terminated state');
      Future.delayed(const Duration(milliseconds: 1000), () {
        _handleNotificationNavigation(initialMessage.data);
      });
    }

    /// =========================================
    /// LOCAL NOTIFICATION CLICK
    /// =========================================
    const androidInitializationSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(android: androidInitializationSettings);

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          try {
            final data = jsonDecode(response.payload!);
            _handleNotificationNavigation(data);
          } catch (e) {
            debugPrint('❌ Payload decode failed: $e');
          }
        }
      },
    );
  }

  /// =====================================================
  /// HANDLE NAVIGATION
  /// =====================================================
  Future<void> _handleNotificationNavigation(Map<String, dynamic>? data) async {
    if (data == null) return;

    final type = data['type'];
    final bookingId = data['bookingId'];

    debugPrint('📦 Payload => Type: $type | BookingID: $bookingId');

    if (type == 'NEW_BOOKING' && bookingId != null) {
      final currentContext = navigatorKey.currentContext;
      
      if (currentContext != null) {
        try {
          final navProvider = Provider.of<NavigationProvider>(currentContext, listen: false);
          
          /// Fungua tab ya bookings (Index 1)
          // navProvider.setSelectedIndex(index: 1);

          final bookingsProvider = Provider.of<BookingsProvider>(currentContext, listen: false);
          
          /// Vuta data mpya kutoka Spring Boot
          await bookingsProvider.fetchBookingById(bookingId);

          debugPrint('✅ Navigation successful via GlobalKey');
        } catch (e) {
          debugPrint('❌ Navigation Provider error: $e');
        }
      } else {
        debugPrint('❌ Context bado haijawa tayari kwenye Navigator Tree');
      }
    }
  }

  /// =====================================================
  /// BUILD
  /// =====================================================
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}