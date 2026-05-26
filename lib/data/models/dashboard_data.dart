import 'package:flutter/material.dart';

class BannerModel {
  final String title;
  final String subtitle;
  final String image;
  
  const BannerModel({
    required this.title,
    required this.subtitle,
    required this.image,
  });
}

class ServiceModel {
  final String name;
  final IconData icon;
  
  const ServiceModel({
    required this.name,
    required this.icon,
  });
}

class ActivityModel {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final bool isPositive;
  
  const ActivityModel({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.isPositive,
  });
}