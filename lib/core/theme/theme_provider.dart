import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';

class ThemeState {
  final AppThemeMode themeMode;
  final AppAccentColor accentColor;

  const ThemeState({
    this.themeMode = AppThemeMode.dark,
    this.accentColor = AppAccentColor.amethyst,
  });

  ThemeState copyWith({
    AppThemeMode? themeMode,
    AppAccentColor? accentColor,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier() : super(const ThemeState()) {
    _loadThemeSettings();
  }

  static const _themeModeKey = 'app_theme_mode';
  static const _accentColorKey = 'app_accent_color';

  Future<void> _loadThemeSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt(_themeModeKey) ?? AppThemeMode.dark.index;
    final accentIndex = prefs.getInt(_accentColorKey) ?? AppAccentColor.amethyst.index;

    state = ThemeState(
      themeMode: AppThemeMode.values[modeIndex.clamp(0, AppThemeMode.values.length - 1)],
      accentColor: AppAccentColor.values[accentIndex.clamp(0, AppAccentColor.values.length - 1)],
    );
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode.index);
  }

  Future<void> setAccentColor(AppAccentColor accent) async {
    state = state.copyWith(accentColor: accent);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentColorKey, accent.index);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});
