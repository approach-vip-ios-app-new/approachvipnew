import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../core/network/realtime_events_service.dart';
import '../../core/theme/app_colors.dart';

/// Frosted 5-tab bottom navigation shell using SVG assets from `assets/icons/`.
class AppBottomNavShell extends StatefulWidget {
  const AppBottomNavShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<AppBottomNavShell> createState() => _AppBottomNavShellState();
}

class _AppBottomNavShellState extends State<AppBottomNavShell>
    with WidgetsBindingObserver {
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (sl.isRegistered<RealtimeEventsService>()) {
      sl<RealtimeEventsService>().connect();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        sl.isRegistered<RealtimeEventsService>()) {
      sl<RealtimeEventsService>().onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  static const _tabs = [
    (label: 'Home', iconPath: 'assets/icons/home.svg'),
    (label: 'Scan', iconPath: 'assets/icons/scan.svg'),
    (label: 'Activities', iconPath: 'assets/icons/activities.svg'),
    (label: 'Chats', iconPath: 'assets/icons/chats.svg'),
    (label: 'Profile', iconPath: 'assets/icons/profile.svg'),
  ];

  // Home (0), Scan (1) and Activities (2) use dark mode surfaces.
  bool get _isDarkTab =>
      navigationShell.currentIndex == 0 ||
      navigationShell.currentIndex == 1 ||
      navigationShell.currentIndex == 2;

  @override
  Widget build(BuildContext context) {
    final isDark = _isDarkTab;
    final bgColor = isDark
        ? AppColors.tabBarDark
        : AppColors.cream.withValues(alpha: 0.94);
    final borderColor = isDark ? AppColors.darkTabBorder : AppColors.line;
    final activeColor = isDark ? AppColors.white : AppColors.ink;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 70 + bottomPadding,
            padding: EdgeInsets.only(bottom: bottomPadding, top: 8),
            decoration: BoxDecoration(
              color: bgColor,
              border: Border(top: BorderSide(color: borderColor)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_tabs.length, (index) {
                final tab = _tabs[index];
                final isSelected = navigationShell.currentIndex == index;
                final color = isSelected ? activeColor : AppColors.mute;

                return Expanded(
                  child: InkWell(
                    onTap: () => navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          tab.iconPath,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
