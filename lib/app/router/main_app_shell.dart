import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/shared/widgets/main_bottom_navigation.dart';

/// Persistent main application shell hosting Home and Folders tabs.
class MainAppShell extends StatelessWidget {
  const MainAppShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  void _onTabSelected(int index) {
    if (index == navigationShell.currentIndex) return;
    navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: navigationShell,
      bottomNavigationBar: MainBottomNavigation(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}

