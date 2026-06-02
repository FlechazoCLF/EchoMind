import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userSettingsProvider =
    StateNotifierProvider<UserSettingsNotifier, UserSettings>((ref) {
  return UserSettingsNotifier();
});

class UserSettings {
  const UserSettings({
    this.nickname = 'EchoMind 用户',
    this.email = '',
    this.avatarText = 'E',
    this.gitRepoUrl = '',
    this.gitBranch = 'main',
  });

  final String nickname;
  final String email;
  final String avatarText;
  final String gitRepoUrl;
  final String gitBranch;

  UserSettings copyWith({
    String? nickname,
    String? email,
    String? avatarText,
    String? gitRepoUrl,
    String? gitBranch,
  }) {
    return UserSettings(
      nickname: nickname ?? this.nickname,
      email: email ?? this.email,
      avatarText: avatarText ?? this.avatarText,
      gitRepoUrl: gitRepoUrl ?? this.gitRepoUrl,
      gitBranch: gitBranch ?? this.gitBranch,
    );
  }
}

class UserSettingsNotifier extends StateNotifier<UserSettings> {
  UserSettingsNotifier() : super(const UserSettings()) {
    load();
  }

  static const _nicknameKey = 'settings_user_name';
  static const _emailKey = 'settings_email';
  static const _avatarTextKey = 'settings_avatar_text';
  static const _gitRepoKey = 'settings_git_repo_url';
  static const _gitBranchKey = 'settings_git_branch';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = UserSettings(
      nickname: prefs.getString(_nicknameKey) ?? 'EchoMind 用户',
      email: prefs.getString(_emailKey) ?? '',
      avatarText: prefs.getString(_avatarTextKey) ?? 'E',
      gitRepoUrl: prefs.getString(_gitRepoKey) ?? '',
      gitBranch: prefs.getString(_gitBranchKey) ?? 'main',
    );
  }

  Future<void> save(UserSettings settings) async {
    final normalized = settings.copyWith(
      nickname: settings.nickname.trim().isEmpty
          ? 'EchoMind 用户'
          : settings.nickname.trim(),
      avatarText: _normalizeAvatar(settings.avatarText),
      gitBranch: settings.gitBranch.trim().isEmpty ? 'main' : settings.gitBranch.trim(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nicknameKey, normalized.nickname);
    await prefs.setString(_emailKey, normalized.email.trim());
    await prefs.setString(_avatarTextKey, normalized.avatarText);
    await prefs.setString(_gitRepoKey, normalized.gitRepoUrl.trim());
    await prefs.setString(_gitBranchKey, normalized.gitBranch);
    state = normalized;
  }

  String _normalizeAvatar(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'E';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }
}
