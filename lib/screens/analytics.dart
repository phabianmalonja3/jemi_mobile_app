import 'package:flutter/material.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final double topContainerHeight = 260.0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: topContainerHeight + 50,
            child: Stack(
              clipBehavior: Clip.none, // Allow overflow for overlapping
              children: [
                // Green Container
                Container(
                  width: double.infinity,
                  height: topContainerHeight,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 20,
                    left: 20,
                    right: 20,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.white.withOpacity(0.2),
                                child: const Icon(
                                  Icons.menu,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Hello PHABIAN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.notifications_none_outlined,
                              color: Colors.white,
                              size: 28,
                            ),
                            onPressed: () => _showNotificationSheet(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Jemigraph Wallet',
                        style: TextStyle(
                          color: Colors.green[100],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '28,913 TZS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.visibility_off_outlined,
                          color: Colors.white,
                          size: 14,
                        ),
                        label: const Text(
                          'Hide balance',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.green[300]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Quick Actions - Fixed positioning
                
              ],
            ),
          ),
          
          // Bottom Section
          Padding(
            padding: const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Analytics',
                  style: TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold, 
                    color: Color(0xFF0F172A)
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: const Center(
                    child: Text(
                      'Mchanganuo wa maingizo na matumizi utakaa hapa...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Separate method for bottom sheet to keep code clean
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
                        color: Color(0xFF0F172A)
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Close', 
                        style: TextStyle(fontWeight: FontWeight.bold)
                      ),
                    )
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    _notificationItem(
                      context,
                      icon: Icons.camera_alt_rounded,
                      title: 'Booking Confirmed',
                      message: 'Your photography session with Studio X has been approved.',
                      time: '2 mins ago',
                      isUnread: true,
                    ),
                    _notificationItem(
                      context,
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Payment Received',
                      message: 'TZS 50,000 has been deposited to your Jemigraph Wallet.',
                      time: '1 hour ago',
                      isUnread: false,
                    ),
                    _notificationItem(
                      context,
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

  Widget _notificationItem(
    BuildContext context, {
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
        color: isUnread ? Theme.of(context).primaryColor.withOpacity(0.04) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread 
              ? Theme.of(context).primaryColor.withOpacity(0.2) 
              : Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: isUnread 
                ? Theme.of(context).primaryColor.withOpacity(0.1) 
                : Colors.grey[100],
            child: Icon(
              icon, 
              color: isUnread ? Theme.of(context).primaryColor : Colors.grey[600]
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
                          fontWeight: isUnread ? FontWeight.bold : FontWeight.w600, 
                          fontSize: 14
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor, 
                          shape: BoxShape.circle
                        ),
                      )
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message, 
                  style: TextStyle(
                    color: Colors.grey[600], 
                    fontSize: 13, 
                    height: 1.3
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time, 
                  style: TextStyle(
                    color: Colors.grey[400], 
                    fontSize: 11
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}