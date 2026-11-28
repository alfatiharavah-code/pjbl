import '../models/user_model.dart';

/// Holds the signed-in user for the current app session.
///
/// Implemented by the Riverpod session notifier in the app and by a simple
/// in-memory store in tests.
abstract class SessionStore {
  UserModel? get currentUser;

  void setCurrentUser(UserModel? user);
}

class InMemorySessionStore implements SessionStore {
  InMemorySessionStore([this._user]);

  UserModel? _user;

  @override
  UserModel? get currentUser => _user;

  @override
  void setCurrentUser(UserModel? user) => _user = user;
}
