class AppConstants {
  static const String appName = 'Chronicle';
  static const String appVersion = '1.0.0';
  static const String workingTitle = 'Chronicle - Privacy-First Journal';

  // Hive Box Names
  static const String journalBoxName = 'chronicle_journal_entries';
  static const String settingsBoxName = 'chronicle_user_settings';
  
  // Secure Storage Keys
  static const String pinHashKey = 'user_pin_hash';
  static const String pinSaltKey = 'user_pin_salt';
  static const String securityQuestionKey = 'user_security_question';
  static const String securityAnswerHashKey = 'user_security_answer_hash';
  static const String autoLockTimeoutKey = 'auto_lock_timeout_seconds';
  
  // Default Settings
  static const int defaultWritingGoalWords = 300;
  static const int defaultAutoLockSeconds = 60; // 1 min idle
}

enum AppUiMode {
  focus,
  timeline,
  insights,
}

enum AppThemeMode {
  system,
  light,
  dark,
}

enum AppAccentColor {
  amethyst,
  emerald,
  obsidian,
  sunset,
  sapphire,
}
