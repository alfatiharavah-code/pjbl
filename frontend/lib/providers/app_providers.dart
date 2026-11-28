import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_client.dart';
import '../core/api/token_storage.dart';
import '../core/constants/app_constants.dart';
import '../models/chat_message_model.dart';
import '../models/competition_model.dart';
import '../models/notification_model.dart';
import '../models/team_invitation_model.dart';
import '../models/team_model.dart';
import '../models/team_request_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/competition_service.dart';
import '../services/notification_service.dart';
import '../services/profile_service.dart';
import '../services/recruitment_service.dart';
import '../services/session_store.dart';
import '../services/sync_service.dart';
import '../services/team_service.dart';

// =============================================================================
// Session
// =============================================================================

/// The signed-in student. `null` when logged out.
class SessionNotifier extends Notifier<UserModel?> implements SessionStore {
  @override
  UserModel? build() => null;

  @override
  UserModel? get currentUser => state;

  @override
  void setCurrentUser(UserModel? user) => state = user;
}

final currentUserProvider = NotifierProvider<SessionNotifier, UserModel?>(SessionNotifier.new);

/// Rebuilds data providers whenever a different user signs in/out.
final _sessionUidProvider = Provider<String?>((ref) => ref.watch(currentUserProvider.select((u) => u?.uid)));

// =============================================================================
// Infrastructure & services
// =============================================================================

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    session: ref.read(currentUserProvider.notifier),
    api: ref.watch(apiClientProvider),
    storage: ref.watch(tokenStorageProvider),
  );
});

final competitionServiceProvider = Provider<CompetitionService>((ref) {
  return CompetitionService(
    api: ref.watch(apiClientProvider),
    session: ref.read(currentUserProvider.notifier),
  );
});

final teamServiceProvider = Provider<TeamService>((ref) => TeamService(api: ref.watch(apiClientProvider)));

final recruitmentServiceProvider = Provider<RecruitmentService>((ref) {
  return RecruitmentService(api: ref.watch(apiClientProvider));
});

final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService(
    api: ref.watch(apiClientProvider),
    session: ref.read(currentUserProvider.notifier),
  );
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(api: ref.watch(apiClientProvider));
});

final chatServiceProvider = Provider<ChatService>((ref) => ChatService(api: ref.watch(apiClientProvider)));

final syncServiceProvider = Provider<SyncService>((ref) => SyncService(api: ref.watch(apiClientProvider)));

// =============================================================================
// Competitions
// =============================================================================

final allCompetitionsProvider = FutureProvider<List<CompetitionModel>>((ref) {
  ref.watch(_sessionUidProvider);
  return ref.watch(competitionServiceProvider).fetchAll();
});

/// Competition categories from the server. Falls back to the built-in list
/// when offline so filters and forms always have options.
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  try {
    final names = await ref.watch(competitionServiceProvider).fetchCategories();
    if (names.isNotEmpty) return names;
  } catch (_) {}
  return AppConstants.competitionCategories.where((c) => c != 'Semua').toList();
});

final bookmarkedCompetitionsProvider = FutureProvider<List<CompetitionModel>>((ref) {
  if (ref.watch(_sessionUidProvider) == null) return const <CompetitionModel>[];
  return ref.watch(competitionServiceProvider).fetchBookmarks();
});

// =============================================================================
// Teams
// =============================================================================

final allTeamsProvider = FutureProvider<List<TeamModel>>((ref) {
  ref.watch(_sessionUidProvider);
  return ref.watch(teamServiceProvider).fetchAll();
});

final teamDetailProvider = FutureProvider.family<TeamModel, String>((ref, teamId) {
  return ref.watch(teamServiceProvider).fetchOne(teamId);
});

/// Teams the current user leads or has joined.
final myTeamsProvider = FutureProvider<List<TeamModel>>((ref) {
  if (ref.watch(_sessionUidProvider) == null) return const <TeamModel>[];
  return ref.watch(teamServiceProvider).fetchMine();
});

// =============================================================================
// Students directory
// =============================================================================

/// Registered TRPL students (excluding admins), visible to signed-in users.
final allUsersProvider = FutureProvider<List<UserModel>>((ref) {
  if (ref.watch(_sessionUidProvider) == null) return const <UserModel>[];
  return ref.watch(profileServiceProvider).fetchStudents();
});

final studentDetailProvider = FutureProvider.family<UserModel, String>((ref, userId) {
  return ref.watch(profileServiceProvider).fetchStudent(userId);
});

// =============================================================================
// Recruitment
// =============================================================================

final teamRequestsProvider = FutureProvider.family<List<TeamRequestModel>, String>((ref, teamId) {
  return ref.watch(recruitmentServiceProvider).fetchTeamRequests(teamId);
});

/// Pending join requests across every team the current user leads.
final pendingRequestsForMyTeamsProvider = FutureProvider<List<TeamRequestModel>>((ref) async {
  if (ref.watch(_sessionUidProvider) == null) return const <TeamRequestModel>[];
  final requests = await ref.watch(recruitmentServiceProvider).fetchRequestsForMyTeams();
  return requests.where((r) => r.isPending).toList();
});

final myInvitationsProvider = FutureProvider<List<TeamInvitationModel>>((ref) {
  if (ref.watch(_sessionUidProvider) == null) return const <TeamInvitationModel>[];
  return ref.watch(recruitmentServiceProvider).fetchMyInvitations();
});

// =============================================================================
// Notifications & chat
// =============================================================================

final allNotificationsProvider = FutureProvider<List<NotificationModel>>((ref) {
  if (ref.watch(_sessionUidProvider) == null) return const <NotificationModel>[];
  return ref.watch(notificationServiceProvider).fetchAll();
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(allNotificationsProvider).value ?? const <NotificationModel>[];
  return notifs.where((n) => !n.isRead).length;
});

/// Team chat messages, refreshed every few seconds while the chat is open.
final teamChatMessagesProvider =
    StreamProvider.autoDispose.family<List<ChatMessageModel>, String>((ref, teamId) async* {
  final service = ref.watch(chatServiceProvider);
  var first = true;

  while (true) {
    try {
      yield await service.fetchMessages(teamId);
    } catch (e) {
      if (first) rethrow;
    }
    first = false;
    await Future<void>.delayed(const Duration(seconds: 4));
  }
});

// =============================================================================
// Refresh helpers
// =============================================================================

/// Reloads everything related to teams and recruitment after a mutation.
void refreshTeamData(WidgetRef ref) {
  ref.invalidate(allTeamsProvider);
  ref.invalidate(myTeamsProvider);
  ref.invalidate(teamDetailProvider);
  ref.invalidate(teamRequestsProvider);
  ref.invalidate(pendingRequestsForMyTeamsProvider);
  ref.invalidate(myInvitationsProvider);
  ref.invalidate(allNotificationsProvider);
}

/// Reloads every remote list (pull-to-refresh on the dashboard).
void refreshAllData(WidgetRef ref) {
  refreshTeamData(ref);
  ref.invalidate(allCompetitionsProvider);
  ref.invalidate(bookmarkedCompetitionsProvider);
  ref.invalidate(allUsersProvider);
}
