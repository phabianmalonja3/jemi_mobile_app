import 'package:flutter/material.dart';
import 'package:idle_detector/idle_detector.dart';
import 'package:jemiapp/core/constants/app_constants.dart';
import 'package:jemiapp/screens/auth/login_screen.dart';
import 'package:jemiapp/screens/payments_screen.dart';
import 'package:jemiapp/theme/theme.dart';
import 'package:jemiapp/core/services/local_storage_service.dart';
import 'package:jemiapp/data/models/user_model.dart';
import 'package:jemiapp/screens/dashboard_screen.dart';
import 'package:jemiapp/screens/bookings_screen.dart';
import 'package:jemiapp/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocalStorageService _storage = LocalStorageService();
  UserModel? _currentUser;
  bool _isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      setState(() => _isLoading = true);

      if (!_storage.isInitialized) {
        await _storage.init();
      }

      _currentUser = await _storage.getUser();
      print('HomeScreen loaded user: ${_currentUser?.name}');
    } catch (e) {
      print('Error loading user: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // This method changes the tab - called from DashboardScreen
  void _changeTab(int index) {
    print('🟢 _changeTab called with index: $index'); // Debug print
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logout() async {
    try {
      await _storage.clearAuth();

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.lock_clock_rounded,
                    color: SystemTheme.primaryColor,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Session Expired',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: const Text(
                'You have been inactive for 1 minute. You have been logged out automatically to protect your account security.',
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    if (mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                        (route) => false,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Logged out due to inactivity.'),
                          backgroundColor: Colors.redAccent,
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 3),
                        ),
                      );
                    }
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(
                      color: SystemTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error during logout: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return IdleDetector(
      idleTime: AppConstants.sessionTimeout,
      onIdle: () {
        _logout();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            // Pass the callback to DashboardScreen
            DashboardScreen(
              onSeeAllBookings: () => _changeTab(1), // This changes to Bookings tab
            ),
            const BookingsScreen(),
            const PaymentsScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              elevation: 0,
              selectedItemColor: SystemTheme.primaryColor,
              unselectedItemColor: Colors.grey.shade400,
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_today_rounded),
                  label: 'Bookings',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance_wallet_rounded),
                  label: 'Payments',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}