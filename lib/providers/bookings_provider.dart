import 'package:flutter/material.dart';

class BookingsProvider extends ChangeNotifier {
  // =====================================================
  // VARIABLES ZA BOOKINGS (Zako za awali)
  // =====================================================
  bool _showAllBookings = false;
  
  bool get showAllBookings => _showAllBookings;
  
  void setShowAllBookings(bool value) {
    _showAllBookings = value;
    notifyListeners();
  }


  int _unreadCount = 0;


  int get unreadCount => _unreadCount;


  void incrementUnreadCount() {
    _unreadCount++;
    notifyListeners(); // Inashtua DashboardHeader ili namba ibadilike papo hapo
  }

  void clearUnreadCount() {
    _unreadCount = 0;
    notifyListeners(); // Inafuta namba kwenye kengele ya arifa
  }

  void reset() {
    _showAllBookings = false;
    _unreadCount = 0; 
    notifyListeners();
  }

  Future<void> fetchBookingById(String bookingId) async {
    try {

      clearUnreadCount();
    } catch (e) {
      debugPrint('❌ Kushindwa kuvuta booking ya arifa: $e');
    }
  }
}