import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_dock/blocs/theme/theme_bloc.dart';
import 'package:mind_dock/blocs/theme/theme_event.dart';
import 'package:mind_dock/blocs/theme/theme_state.dart';

void main() {
  group('ThemeBloc', () {
    late ThemeBloc themeBloc;

    setUp(() {
      themeBloc = ThemeBloc();
    });

    tearDown(() {
      themeBloc.close();
    });

    test('initial state should be light theme', () {
      expect(themeBloc.state.themeMode, ThemeMode.light);
      expect(themeBloc.state.isDarkMode, false);
    });

    blocTest<ThemeBloc, ThemeState>(
      'emits dark theme when ToggleTheme is added from light',
      build: () => ThemeBloc(),
      act: (bloc) => bloc.add(ToggleTheme()),
      expect: () => [
        isA<ThemeState>()
            .having((s) => s.themeMode, 'themeMode', ThemeMode.dark)
            .having((s) => s.isDarkMode, 'isDarkMode', true),
      ],
    );

    blocTest<ThemeBloc, ThemeState>(
      'emits light theme when ToggleTheme is added from dark',
      build: () => ThemeBloc(),
      seed: () => const ThemeState(themeMode: ThemeMode.dark),
      act: (bloc) => bloc.add(ToggleTheme()),
      expect: () => [
        isA<ThemeState>()
            .having((s) => s.themeMode, 'themeMode', ThemeMode.light)
            .having((s) => s.isDarkMode, 'isDarkMode', false),
      ],
    );

    blocTest<ThemeBloc, ThemeState>(
      'emits dark theme when SetThemeMode(true) is added',
      build: () => ThemeBloc(),
      act: (bloc) => bloc.add(const SetThemeMode(true)),
      expect: () => [
        isA<ThemeState>()
            .having((s) => s.themeMode, 'themeMode', ThemeMode.dark)
            .having((s) => s.isDarkMode, 'isDarkMode', true),
      ],
    );

    blocTest<ThemeBloc, ThemeState>(
      'emits light theme when SetThemeMode(false) is added',
      build: () => ThemeBloc(),
      seed: () => const ThemeState(themeMode: ThemeMode.dark),
      act: (bloc) => bloc.add(const SetThemeMode(false)),
      expect: () => [
        isA<ThemeState>()
            .having((s) => s.themeMode, 'themeMode', ThemeMode.light)
            .having((s) => s.isDarkMode, 'isDarkMode', false),
      ],
    );
  });

  group('ThemeState', () {
    test('initial state should have correct default values', () {
      const state = ThemeState();

      expect(state.themeMode, ThemeMode.light);
      expect(state.isDarkMode, false);
    });

    test('copyWith should create new state with updated fields', () {
      const original = ThemeState();

      final copied = original.copyWith(themeMode: ThemeMode.dark);

      expect(copied.themeMode, ThemeMode.dark);
      expect(copied.isDarkMode, true);
      expect(original.themeMode, ThemeMode.light);
    });

    test('isDarkMode should return true when themeMode is dark', () {
      const state = ThemeState(themeMode: ThemeMode.dark);

      expect(state.isDarkMode, true);
    });

    test('isDarkMode should return false when themeMode is light', () {
      const state = ThemeState(themeMode: ThemeMode.light);

      expect(state.isDarkMode, false);
    });

    test('isDarkMode should return false when themeMode is system', () {
      const state = ThemeState(themeMode: ThemeMode.system);

      expect(state.isDarkMode, false);
    });

    test('props should contain themeMode', () {
      const state = ThemeState(themeMode: ThemeMode.dark);

      expect(state.props, [ThemeMode.dark]);
    });

    test('equality should work correctly', () {
      const state1 = ThemeState(themeMode: ThemeMode.dark);
      const state2 = ThemeState(themeMode: ThemeMode.dark);
      const state3 = ThemeState(themeMode: ThemeMode.light);

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });
  });

  group('ThemeEvent', () {
    test('ToggleTheme should have empty props', () {
      final event = ToggleTheme();

      expect(event.props, isEmpty);
    });

    test('SetThemeMode should have correct props', () {
      final event1 = SetThemeMode(true);
      final event2 = SetThemeMode(true);
      final event3 = SetThemeMode(false);

      expect(event1.props, equals(event2.props));
      expect(event1.props, isNot(equals(event3.props)));
      expect(event1.isDark, true);
      expect(event3.isDark, false);
    });

    test('ToggleTheme should be equal for same instance', () {
      final event1 = ToggleTheme();
      final event2 = ToggleTheme();

      expect(event1, equals(event2));
    });
  });
}
