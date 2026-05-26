
import 'package:flutter/material.dart';

class BookingsProvider extends ChangeNotifier {
  bool _showAllBookings = false;
  
  bool get showAllBookings => _showAllBookings;
  
  void setShowAllBookings(bool value) {
    _showAllBookings = value;
    notifyListeners();
  }
  
  void reset() {
    _showAllBookings = false;
    notifyListeners();
  }
}