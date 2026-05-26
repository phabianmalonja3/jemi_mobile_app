// lib/screens/onboarding_screen_minimal.dart
import 'package:flutter/material.dart';
import 'package:jemiapp/theme/theme.dart';
import 'package:jemiapp/screens/auth/login_screen.dart';
import 'package:jemiapp/core/services/local_storage_service.dart';

class OnboardingScreenMinimal extends StatefulWidget {
  const OnboardingScreenMinimal({super.key});

  @override
  State<OnboardingScreenMinimal> createState() => _OnboardingScreenMinimalState();
}

class _OnboardingScreenMinimalState extends State<OnboardingScreenMinimal> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'Find Your Perfect Photographer',
      'description': 'Browse through our curated list of professional photographers',
      'icon': Icons.search_rounded,
    },
    {
      'title': 'Book with Confidence',
      'description': 'Secure payments and easy booking management',
      'icon': Icons.security_rounded,
    },
    {
      'title': 'Capture Memories',
      'description': 'Get beautiful photos for your special moments',
      'icon': Icons.camera_alt_rounded,
    },
  ];

  Future<void> _completeOnboarding() async {
    final storage = LocalStorageService();
    await storage.setOnboardingSeen();
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SystemTheme.backgroundColor,
      body: Column(
        children: [
          // Skip button
          Padding(
            padding: const EdgeInsets.only(top: 60, right: 24),
            child: Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _completeOnboarding,
                child: Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: 16,
                    color: SystemTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          
          // PageView
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (page) => setState(() => _currentPage = page),
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                return _buildPage(_pages[index]);
              },
            ),
          ),
          
          // Bottom section
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                // Dots indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 32 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: _currentPage == index
                            ? SystemTheme.primaryColor
                            : Colors.grey[300],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Next/Get Started button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage == _pages.length - 1) {
                        _completeOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SystemTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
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
  
  Widget _buildPage(Map<String, dynamic> page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: SystemTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              page['icon'],
              size: 60,
              color: SystemTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 48),
          Text(
            page['title'],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page['description'],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: SystemTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}