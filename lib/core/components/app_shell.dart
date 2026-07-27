import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/components/app_bottom_nav.dart';
import 'package:invigil_app/core/design_system/app_color_scheme.dart';
import 'package:invigil_app/core/router/app_routes.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static int tabIndexForLocation(String location) {
    if (location == AppRoutes.takeAttendance ||
        location.startsWith('${AppRoutes.takeAttendance}/')) {
      return 1;
    }
    if (location == AppRoutes.sessions ||
        location.startsWith('${AppRoutes.sessions}/')) {
      return 2;
    }
    if (location == AppRoutes.invigilators ||
        location.startsWith('${AppRoutes.invigilators}/')) {
      return 3;
    }
    if (location == AppRoutes.settings ||
        location.startsWith('${AppRoutes.settings}/')) {
      return 4;
    }
    return 0;
  }

  static String locationForTabIndex(int index) {
    switch (index) {
      case 0:
        return AppRoutes.home;
      case 1:
        return AppRoutes.takeAttendance;
      case 2:
        return AppRoutes.sessions;
      case 3:
        return AppRoutes.invigilators;
      case 4:
        return AppRoutes.settings;
      default:
        return AppRoutes.home;
    }
  }

  void _onTabSelected(BuildContext context, int index) {
    final targetLocation = locationForTabIndex(index);
    if (targetLocation == location) {
      return;
    }

    context.go(targetLocation);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      body: child,
      bottomNavigationBar: AppBottomNav(
        currentIndex: tabIndexForLocation(location),
        onTap: (index) => _onTabSelected(context, index),
      ),
    );
  }
}
