class SecuritySettings {
  final bool isPinEnabled;
  final String? securityQuestion;
  final int autoLockSeconds;

  const SecuritySettings({
    this.isPinEnabled = false,
    this.securityQuestion,
    this.autoLockSeconds = 60,
  });

  SecuritySettings copyWith({
    bool? isPinEnabled,
    String? securityQuestion,
    int? autoLockSeconds,
  }) {
    return SecuritySettings(
      isPinEnabled: isPinEnabled ?? this.isPinEnabled,
      securityQuestion: securityQuestion ?? this.securityQuestion,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
    );
  }
}
