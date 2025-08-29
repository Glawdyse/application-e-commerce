class UserSession {
  static final UserSession _instance = UserSession._internal();

  factory UserSession() {
    return _instance;
  }

  UserSession._internal();

  String? _accessToken;
  String? _username;

  String? get accessToken => _accessToken;
  String? get username => _username;

  void setSession(String accessToken, String username) {
    _accessToken = accessToken;
    _username = username;
  }

  void clearSession() {
    _accessToken = null;
    _username = null;
  }
}
