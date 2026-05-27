// // lib/core/providers/notification_provider.dart
// import 'package:flutter/material.dart';
// import 'package:jemiapp/core/services/notification_service.dart';
// import '../services/notification_service.dart';

// class NotificationProvider extends ChangeNotifier {
//   List<Map<String, dynamic>> _notifications = [];
//   int _unreadCount = 0;
  
//   List<Map<String, dynamic>> get notifications => _notifications;
//   int get unreadCount => _unreadCount;

//   NotificationProvider() {
//     // Setup notification tap handler
//     NotificationService.onNotificationTap = (data) {
//       _handleNotificationTap(data);
//     };
//   }

//   void addNotification(Map<String, dynamic> notification) {
//     _notifications.insert(0, {
//       ...notification,
//       'timestamp': DateTime.now(),
//       'isRead': false,
//     });
//     _unreadCount++;
//     notifyListeners();
//   }

//   void markAsRead(int index) {
//     if (index < _notifications.length) {
//       _notifications[index]['isRead'] = true;
//       _unreadCount--;
//       notifyListeners();
//     }
//   }

//   void markAllAsRead() {
//     for (var notification in _notifications) {
//       notification['isRead'] = true;
//     }
//     _unreadCount = 0;
//     notifyListeners();
//   }

//   void _handleNotificationTap(Map<String, dynamic> data) {
//     // This will be handled by the navigation system
//     print('🔔 Notification tapped: $data');
//   }

//   void clearAll() {
//     _notifications.clear();
//     _unreadCount = 0;
//     notifyListeners();
//   }
// }