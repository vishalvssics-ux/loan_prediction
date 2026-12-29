class UserSettings {
  const UserSettings({
    this.pushNotifications = true,
    this.emailAlerts = true,
    this.biometricLogin = false,
    this.aiInsightsSharing = true,
  });

  final bool pushNotifications;
  final bool emailAlerts;
  final bool biometricLogin;
  final bool aiInsightsSharing;

  UserSettings copyWith({
    bool? pushNotifications,
    bool? emailAlerts,
    bool? biometricLogin,
    bool? aiInsightsSharing,
  }) {
    return UserSettings(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      emailAlerts: emailAlerts ?? this.emailAlerts,
      biometricLogin: biometricLogin ?? this.biometricLogin,
      aiInsightsSharing: aiInsightsSharing ?? this.aiInsightsSharing,
    );
  }
}
