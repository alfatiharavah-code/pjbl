import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/student_model.dart';
import '../models/competition_model.dart';
import '../models/team_model.dart';
import '../models/team_request_model.dart';
import '../models/team_invitation_model.dart';
import '../models/notification_model.dart';
import '../models/chat_message_model.dart';
import '../services/app_database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase.instance;
});

// Current Authenticated User Provider
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.currentUserStream;
});

// All TRPL Master Students Provider
final allStudentsProvider = StreamProvider<List<StudentModel>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.studentsStream;
});

// All Registered TRPL Users / Profiles Provider
final allUsersProvider = StreamProvider<List<UserModel>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.usersStream;
});

// Competitions Provider
final allCompetitionsProvider = StreamProvider<List<CompetitionModel>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.competitionsStream;
});

// Teams Provider
final allTeamsProvider = StreamProvider<List<TeamModel>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.teamsStream;
});

// Requests Provider
final allRequestsProvider = StreamProvider<List<TeamRequestModel>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.requestsStream;
});

// Invitations Provider
final allInvitationsProvider = StreamProvider<List<TeamInvitationModel>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.invitationsStream;
});

// Notifications Provider
final allNotificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.notificationsStream;
});

// Unread Notifications Count for current user
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final notifsAsync = ref.watch(allNotificationsProvider);

  final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
  if (user == null) return 0;

  final notifs = notifsAsync.value ?? ref.watch(appDatabaseProvider).allNotifications;
  return notifs.where((n) => n.receiverId == user.uid && !n.isRead).length;
});

// My Teams (Owner or Member)
final myTeamsProvider = Provider<List<TeamModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final teamsAsync = ref.watch(allTeamsProvider);

  final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
  if (user == null) return [];

  final teams = teamsAsync.value ?? ref.watch(appDatabaseProvider).allTeams;
  return teams.where((t) => t.isMember(user.uid)).toList();
});

// Bookmarked Competitions
final bookmarkedCompetitionsProvider = Provider<List<CompetitionModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final compsAsync = ref.watch(allCompetitionsProvider);

  final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
  if (user == null) return [];

  final comps = compsAsync.value ?? ref.watch(appDatabaseProvider).allCompetitions;
  return comps.where((c) => user.bookmarkedCompetitionIds.contains(c.competitionId)).toList();
});

// Chat Messages Provider for specific team
final teamChatMessagesProvider = StreamProvider.family<List<ChatMessageModel>, String>((ref, teamId) {
  final db = ref.watch(appDatabaseProvider);
  return db.chatStream.map((messages) => messages.where((m) => m.chatId == teamId).toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt)));
});

// Pending Requests Received for My Owned Teams
final pendingRequestsForMyTeamsProvider = Provider<List<TeamRequestModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final requestsAsync = ref.watch(allRequestsProvider);

  final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
  if (user == null) return [];

  final requests = requestsAsync.value ?? ref.watch(appDatabaseProvider).allRequests;
  return requests.where((r) => r.ownerId == user.uid && r.isPending).toList();
});

// Invitations Received for Me
final myInvitationsProvider = Provider<List<TeamInvitationModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final invitesAsync = ref.watch(allInvitationsProvider);

  final user = userAsync.value ?? ref.watch(appDatabaseProvider).currentUser;
  if (user == null) return [];

  final invites = invitesAsync.value ?? ref.watch(appDatabaseProvider).allInvitations;
  return invites.where((i) => i.receiverId == user.uid).toList();
});
