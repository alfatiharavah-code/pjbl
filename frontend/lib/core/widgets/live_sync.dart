import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';

/// Keeps the app's data fresh while it is open.
///
/// Every [interval], and whenever the app returns to the foreground, it asks
/// the server for change fingerprints (`GET /sync`) and reloads only the
/// lists whose fingerprint changed. Polling stops while the app is in the
/// background. Lists keep showing their previous data while they reload, so
/// the screen never flashes empty.
class LiveSync extends ConsumerStatefulWidget {
  final Widget child;
  final Duration interval;

  const LiveSync({super.key, required this.child, this.interval = const Duration(seconds: 15)});

  @override
  ConsumerState<LiveSync> createState() => _LiveSyncState();
}

class _LiveSyncState extends ConsumerState<LiveSync> {
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;
  Map<String, String>? _lastVersions;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _check();
        _start();
      },
      onPause: _stop,
      onHide: _stop,
    );
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (_) => _check());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _check() async {
    if (_checking || !mounted || ref.read(currentUserProvider) == null) return;
    _checking = true;

    try {
      final versions = await ref.read(syncServiceProvider).fetchVersions();
      if (!mounted) return;

      final previous = _lastVersions;
      _lastVersions = versions;

      // First response only records the baseline: data was just loaded.
      if (previous == null) return;

      final changed = versions.keys.where((k) => previous[k] != versions[k]).toSet();
      if (changed.isNotEmpty) _refresh(changed);
    } catch (_) {
      // Offline or server hiccup: try again on the next tick.
    } finally {
      _checking = false;
    }
  }

  void _refresh(Set<String> changed) {
    if (changed.contains('categories')) {
      ref.invalidate(categoriesProvider);
    }
    if (changed.contains('competitions')) {
      ref.invalidate(allCompetitionsProvider);
      ref.invalidate(bookmarkedCompetitionsProvider);
    }
    if (changed.contains('teams') || changed.contains('my_teams')) {
      ref.invalidate(allTeamsProvider);
      ref.invalidate(myTeamsProvider);
      ref.invalidate(teamDetailProvider);
    }
    if (changed.contains('team_requests')) {
      ref.invalidate(pendingRequestsForMyTeamsProvider);
      ref.invalidate(teamRequestsProvider);
    }
    if (changed.contains('invitations')) {
      ref.invalidate(myInvitationsProvider);
    }
    if (changed.contains('notifications')) {
      ref.invalidate(allNotificationsProvider);
    }
    if (changed.contains('students')) {
      ref.invalidate(allUsersProvider);
      ref.invalidate(studentDetailProvider);
    }
    if (changed.contains('me')) {
      // Updates the session user (profile, skills, bookmarks, verification).
      ref.read(profileServiceProvider).refreshMe().ignore();
    }
  }

  @override
  void dispose() {
    _stop();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
