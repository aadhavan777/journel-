import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/constants.dart';

class UiModeNotifier extends StateNotifier<AppUiMode> {
  UiModeNotifier() : super(AppUiMode.focus);

  void setMode(AppUiMode mode) {
    state = mode;
  }
}

final uiModeProvider = StateNotifierProvider<UiModeNotifier, AppUiMode>((ref) {
  return UiModeNotifier();
});
