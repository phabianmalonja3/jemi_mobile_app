import 'package:flutter/material.dart';
import 'package:jemiapp/theme/theme.dart';
import '../data/models/dashboard_data.dart';

class ServicesList extends StatelessWidget {
  final List<ServiceModel> services;
  
  const ServicesList({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Our Services', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SystemTheme.textPrimary)
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All', 
                style: TextStyle(color: SystemTheme.primaryColor, fontWeight: FontWeight.w600)
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110, 
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: services.length,
            itemBuilder: (context, index) => _buildServiceCard(services[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard(ServiceModel service) {
    // MBINU YA HARAKA: Tunatengeneza IconData mpya yenye sifa za outlined kutoka kwenye icon ya asili
    final outlinedIcon = IconData(
      service.icon.codePoint,
      fontFamily: service.icon.fontFamily ?? 'MaterialIcons',
      fontPackage: service.icon.fontPackage,
      matchTextDirection: service.icon.matchTextDirection,
    );

    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SystemTheme.primaryColor, 
              borderRadius: BorderRadius.circular(50), // Mdundo kamili wa duara
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.2), 
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              outlinedIcon, // Tunatumia icon tuliyoibadilisha kuwa outlined hapa
              color: Colors.white, 
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            service.name, 
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: SystemTheme.textSecondary), 
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis, 
          ),
        ],
      ),
    );
  }
}