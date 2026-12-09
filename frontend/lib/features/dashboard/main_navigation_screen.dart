import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/live_sync.dart';
import '../../core/widgets/skill_link_background.dart';
import 'dashboard_screen.dart';
import '../teams/browse_teams_screen.dart';
import '../competitions/competitions_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';

class MainNavigationScreen extends ConsumerStatefulWidget {
  final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigateTab: _onTabTapped),
      BrowseTeamsScreen(onBack: () => _onTabTapped(0)),
      CompetitionsScreen(onBack: () => _onTabTapped(0)),
      NotificationsScreen(onBack: () => _onTabTapped(0)),
      ProfileScreen(onBack: () => _onTabTapped(0)),
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          _onTabTapped(0);
        }
      },
      child: LiveSync(
        child: Scaffold(
          body: SkillLinkBackground(
            child: IndexedStack(index: _currentIndex, children: screens),
          ),
        ),
      ),
    );
  }
}
