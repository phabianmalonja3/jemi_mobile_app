
import 'package:flutter/material.dart';
import 'package:jemiapp/theme/theme.dart';
import 'package:provider/provider.dart';
// 1. Hakikisha umeimport provider wako wa Bookings hapa
import 'package:jemiapp/providers/bookings_provider.dart'; 

class DashboardHeader extends StatelessWidget {
  final String fullName;
  final String initials;
  final VoidCallback onProfileTap;
  final VoidCallback onNotificationTap;
  
  const DashboardHeader({
    super.key,
    required this.fullName,
    required this.initials,
    required this.onProfileTap,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(color: SystemTheme.primaryColor),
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
              _buildProfileSection(),
              _buildNotificationButton(context), // <--- Tunasogeza context hapa
            ],
          ),
          const SizedBox(height: 20),
          _buildWalletInfo(),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return Row(
      children: [
        GestureDetector(
          onTap: onProfileTap,
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hello', style: TextStyle(color: Colors.white70, fontSize: 12)),
            Text(fullName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  // 2. Tumeongeza BuildContext hapa ili kusikiliza mabadiliko
  Widget _buildNotificationButton(BuildContext context) {
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final int unreadCount = bookingsProvider.unreadCount; // Tunasoma count kutoka provider

    return IconButton(
  onPressed: onNotificationTap,
  
  icon: unreadCount == 0
      ? const Icon(
          Icons.notifications_none_outlined,
          color: Colors.white,
          size: 28,
        )
      // Kama unreadCount ipo (zaidi ya 0), tunaifungia ndani ya Badge ya asili ya Flutter
      : Badge(
          backgroundColor: Colors.red,
          label: Text(
            '$unreadCount',
            style: const TextStyle(
              color: Colors.white, 
              fontSize: 10, 
              fontWeight: FontWeight.bold,
            ),
          ),
          child: const Icon(
            Icons.notifications_none_outlined, 
            color: Colors.white, 
            size: 28,
          ),
        ),
);
  }

  Widget _buildWalletInfo() {
    return Column(
      children: [
        Text('Jemigraph Wallet', style: TextStyle(color: Colors.green[100], fontSize: 14)),
        const SizedBox(height: 4),
        const Text('28,913 TZS', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.visibility_off_outlined, color: Colors.white, size: 14),
          label: const Text('Hide balance', style: TextStyle(color: Colors.white, fontSize: 11)),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Colors.green[300]!),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          ),
        ),
      ],
    );
  }
}