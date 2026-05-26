import 'package:flutter/material.dart';
import 'package:jemiapp/theme/theme.dart';

class QuickActions extends StatelessWidget {
  final Function(String) onActionTap;
  
  const QuickActions({super.key, required this.onActionTap});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: -20,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 0.45, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(icon: Icons.qr_code_scanner_rounded, label: 'Scan QR', action: 'scan'),
            _buildActionButton(icon: Icons.add_card_rounded, label: 'Top Up', action: 'topup'),
            _buildActionButton(icon: Icons.send_rounded, label: 'Send', action: 'send'),
            _buildActionButton(icon: Icons.history_rounded, label: 'History', action: 'history'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required String action}) {
    return Expanded(
      child: InkWell(
        onTap: () => onActionTap(action),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: SystemTheme.primaryColor.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icon, color: SystemTheme.primaryColor, size: 24),
              ),
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: SystemTheme.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}