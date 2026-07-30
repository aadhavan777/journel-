import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'security_service.dart';

class AppLockState {
  final bool isLocked;
  final bool isPinConfigured;

  const AppLockState({
    required this.isLocked,
    required this.isPinConfigured,
  });

  AppLockState copyWith({
    bool? isLocked,
    bool? isPinConfigured,
  }) {
    return AppLockState(
      isLocked: isLocked ?? this.isLocked,
      isPinConfigured: isPinConfigured ?? this.isPinConfigured,
    );
  }
}

class AppLockNotifier extends StateNotifier<AppLockState> with WidgetsBindingObserver {
  final SecurityService _securityService;

  AppLockNotifier(this._securityService)
      : super(const AppLockState(isLocked: false, isPinConfigured: false)) {
    WidgetsBinding.instance.addObserver(this);
    checkSecurityStatus();
  }

  Future<void> checkSecurityStatus() async {
    final configured = await _securityService.hasPinSet();
    state = state.copyWith(
      isPinConfigured: configured,
      isLocked: configured ? true : false,
    );
  }

  void unlock() {
    state = state.copyWith(isLocked: false);
  }

  void lock() {
    if (state.isPinConfigured) {
      state = state.copyWith(isLocked: true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      lock();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

final securityServiceProvider = Provider<SecurityService>((ref) {
  return SecurityService();
});

final appLockProvider = StateNotifierProvider<AppLockNotifier, AppLockState>((ref) {
  return AppLockNotifier(ref.watch(securityServiceProvider));
});
