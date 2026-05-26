// lib/data/models/onboarding_model.dart
import 'package:flutter/material.dart';

class OnboardingItem {
  final String title;
  final String description;
  final Icon icon;
  final String imagePath; // Optional: unaweza kutumia images badala ya icons
  
  OnboardingItem({
    required this.title,
    required this.description,
    required this.icon,
    this.imagePath = '',
  });
}