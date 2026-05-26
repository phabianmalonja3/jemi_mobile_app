
import 'package:flutter/material.dart';

class NavigationProvider extends ChangeNotifier {
  int _selectedIndex = 0;
  
  int get selectedIndex => _selectedIndex;
  
  void changeTab(int index) {
    if (_selectedIndex != index) {
      _selectedIndex = index;
      notifyListeners(); // This will rebuild UI
    }
  }
  
  void resetToHome() {
    _selectedIndex = 0;
    notifyListeners();
  }
}