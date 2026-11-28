import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/live_sync.dart';
import '../../providers/app_providers.dart';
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
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);

    final screens = [
      DashboardScreen(onNavigateTab: _onTabTapped),
      const BrowseTeamsScreen(),
      const CompetitionsScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];

    return LiveSync(
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: screens),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _onTabTapped,
            backgroundColor: Colors.white,
            indicatorColor: AppColors.primarySurface,
            elevation: 0,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(
                  Icons.home_rounded,
                  color: AppColors.primary,
                ),
                label: 'Beranda',
              ),
              const NavigationDestination(
                icon: Icon(Icons.group_outlined),
                selectedIcon: Icon(
                  Icons.group_rounded,
                  color: AppColors.primary,
                ),
                label: 'Cari Tim',
              ),
              const NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.primary,
                ),
                label: 'Lomba',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unreadNotifs > 0,
                  label: Text(
                    unreadNotifs.toString(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: AppColors.danger,
                  child: const Icon(Icons.notifications_none_rounded),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unreadNotifs > 0,
                  label: Text(
                    unreadNotifs.toString(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: AppColors.danger,
                  child: const Icon(
                    Icons.notifications_rounded,
                    color: AppColors.primary,
                  ),
                ),
                label: 'Notifikasi',
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                ),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
