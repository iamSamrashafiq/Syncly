import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../people/presentation/pages/people_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import 'chat_dashboard_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 1; // Default to Chat (index 1) active

  final List<Widget> _pages = const [
    PeoplePage(),
    ChatDashboardPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody:
          true, // Allow content to scroll behind the floating bottom bar
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: _buildFloatingBottomBar(),
    );
  }

  Widget _buildFloatingBottomBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        24.0,
        0,
        24.0,
        34.0,
      ), // Custom margins to float the bar
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(
            index: 0,
            activeIcon: Icons.celebration, // Party/Horn icon
            inactiveIcon: Icons.celebration_outlined,
            label: 'People',
          ),
          _buildNavItem(
            index: 1,
            activeIcon: Icons.chat_bubble_rounded,
            inactiveIcon: Icons.chat_bubble_outline_rounded,
            label: 'Chat',
          ),
          _buildNavItem(
            index: 2,
            activeIcon: Icons.person_rounded,
            inactiveIcon: Icons.person_outline_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;
    const double circleSize = 56;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: circleSize,
        height: circleSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : AppColors.lightGrey,
        ),
        alignment: Alignment.center,
        child: Icon(
          isSelected ? activeIcon : inactiveIcon,
          color: isSelected ? AppColors.white : AppColors.grey,
          size: 26,
        ),
      ),
    );
  }
}
