import 'package:flutter/material.dart';
import 'package:jemiapp/theme/theme.dart';
import 'package:jemiapp/data/models/dashboard_data.dart';
import 'package:jemiapp/widgets/dashboard_header.dart';
import 'package:jemiapp/widgets/quick_actions.dart';
import 'package:jemiapp/widgets/banner_slider.dart';
import 'package:jemiapp/widgets/services_list.dart';
import 'package:jemiapp/widgets/summary_cards.dart';
import 'package:jemiapp/widgets/recent_activity.dart';
import 'package:jemiapp/core/services/local_storage_service.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onSeeAllBookings; // Receives callback from HomeScreen

  const DashboardScreen({super.key, this.onSeeAllBookings});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LocalStorageService _storage = LocalStorageService();

  String firstName = "";
  String lastName = "";
  String fullName = "";
  String initials = "";
  bool _isLoading = true;

  final List<BannerModel> banners = const [
    BannerModel(
      title: 'Special Offer',
      subtitle: 'Get 20% off on photography services',
      image: '📸',
    ),
    BannerModel(
      title: 'New Feature',
      subtitle: 'Video editing services now available',
      image: '🎥',
    ),
    BannerModel(
      title: 'Referral Program',
      subtitle: 'Invite friends and earn TZS 10,000',
      image: '👥',
    ),
  ];

  final List<ServiceModel> services = const [
    ServiceModel(name: 'Photography', icon: Icons.camera_alt_rounded),
    ServiceModel(name: 'Videography', icon: Icons.videocam_rounded),
    ServiceModel(name: 'Editing', icon: Icons.edit_rounded),
    ServiceModel(name: 'Wedding', icon: Icons.favorite_rounded),
    ServiceModel(name: 'Portrait', icon: Icons.person_rounded),
    ServiceModel(name: 'Event', icon: Icons.event_rounded),
  ];

  final List<ActivityModel> activities = const [
    ActivityModel(
      title: 'Payment Received',
      subtitle: '+ TZS 25,000 from John Doe',
      time: '2 hours ago',
      icon: Icons.payment_rounded,
      isPositive: true,
    ),
    ActivityModel(
      title: 'Booking Created',
      subtitle: 'Photoshoot session - Studio X',
      time: 'Yesterday',
      icon: Icons.camera_alt_rounded,
      isPositive: true,
    ),
    ActivityModel(
      title: 'Withdrawal',
      subtitle: '- TZS 10,000 to Mobile Money',
      time: 'Yesterday',
      icon: Icons.logout_rounded,
      isPositive: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _storage.getUser();
      if (user != null) {
        setState(() {
          fullName = user.fullName;
          firstName = user.firstName;
          lastName = user.lastName;
          initials = user.initials;
          _isLoading = false;
        });
      } else {
        setState(() {
          firstName = "PHABIAN";
          lastName = "JEMI";
          fullName = "PHABIAN JEMI";
          initials = "PJ";
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading user: $e');
      setState(() {
        firstName = "PHABIAN";
        lastName = "JEMI";
        fullName = "PHABIAN JEMI";
        initials = "PJ";
        _isLoading = false;
      });
    }
  }

  // This method calls the parent's callback
  void _handleSeeAllBookings() {
    print('🔵 _handleSeeAllBookings called'); // Debug print
    widget.onSeeAllBookings?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 310,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                DashboardHeader(
                  fullName: fullName,
                  initials: initials,
                  onProfileTap: () => _showProfileOptions(context),
                  onNotificationTap: () => _showNotificationSheet(context),
                ),
                QuickActions(
                  onActionTap: (action) => _handleQuickAction(context, action),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 40,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BannerSlider(banners: banners),
                const SizedBox(height: 24),
                ServicesList(services: services),
                const SizedBox(height: 24),
                SummaryCards(
                  onSeeAllBookings: _handleSeeAllBookings, // PASS THE CALLBACK
                ),
                const SizedBox(height: 24),
                // Pass the callback to RecentActivity
                RecentActivity(
                  activities: activities,
                  onSeeAllTap:
                      _handleSeeAllBookings, // This passes the callback down
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleQuickAction(BuildContext context, String action) {
    switch (action) {
      case 'scan':
        _showComingSoon(context, 'Scan QR');
        break;
      case 'topup':
        _showComingSoon(context, 'Top Up');
        break;
      case 'send':
        _showComingSoon(context, 'Send Money');
        break;
      case 'history':
        _showComingSoon(context, 'Transaction History');
        break;
    }
  }

  void _showProfileOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: SystemTheme.primaryColor.withOpacity(0.1),
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: SystemTheme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'View and edit profile',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('My Profile'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Help & Support'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showLogoutDialog(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNotificationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: SystemTheme.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Close',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: [
                    _buildNotificationItem(
                      icon: Icons.camera_alt_rounded,
                      title: 'Booking Confirmed',
                      message:
                          'Your photography session with Studio X has been approved.',
                      time: '2 mins ago',
                      isUnread: true,
                    ),
                    _buildNotificationItem(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Payment Received',
                      message:
                          'TZS 50,000 has been deposited to your Jemigraph Wallet.',
                      time: '1 hour ago',
                      isUnread: false,
                    ),
                    _buildNotificationItem(
                      icon: Icons.local_offer_rounded,
                      title: 'New Discount Offer!',
                      message: 'Get 20% off on your next indoor shoot booking.',
                      time: 'Yesterday',
                      isUnread: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String message,
    required String time,
    required bool isUnread,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread
            ? SystemTheme.primaryColor.withOpacity(0.04)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread
              ? SystemTheme.primaryColor.withOpacity(0.2)
              : Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: isUnread
                ? SystemTheme.primaryColor.withOpacity(0.1)
                : Colors.grey[100],
            child: Icon(
              icon,
              color: isUnread ? SystemTheme.primaryColor : Colors.grey[600],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontWeight: isUnread
                              ? FontWeight.bold
                              : FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: SystemTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: TextStyle(color: Colors.grey[400], fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final storage = LocalStorageService();
              await storage.clearAuth();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!'),
        backgroundColor: SystemTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
