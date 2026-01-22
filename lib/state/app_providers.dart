import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global app providers for state management
/// This file contains all the main providers used throughout the app

/// Theme mode provider (light/dark mode)
final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setThemeMode(ThemeMode mode) => state = mode;
}

/// App state provider for overall app status
final appStateProvider =
    NotifierProvider<AppStateNotifier, AppState>(AppStateNotifier.new);

class AppStateNotifier extends Notifier<AppState> {
  @override
  AppState build() => const AppState();

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void setInitialized(bool initialized) {
    state = state.copyWith(isInitialized: initialized);
  }
}

/// App state model
class AppState {
  final bool isLoading;
  final bool isInitialized;
  final String? error;

  const AppState({
    this.isLoading = false,
    this.isInitialized = false,
    this.error,
  });

  AppState copyWith({
    bool? isLoading,
    bool? isInitialized,
    String? error,
  }) {
    return AppState(
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      error: error,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppState &&
        other.isLoading == isLoading &&
        other.isInitialized == isInitialized &&
        other.error == error;
  }

  @override
  int get hashCode {
    return isLoading.hashCode ^ isInitialized.hashCode ^ error.hashCode;
  }
}
