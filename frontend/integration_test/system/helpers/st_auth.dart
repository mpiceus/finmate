import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/features/auth/presentation/auth_screens.dart';
import 'package:finmate_app/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'st_ui.dart';

Future<void> submitLogin(WidgetTester t, String email, String password) async {
  await waitFor(t, find.byType(WelcomeScreen));
  await tapVisible(t, find.widgetWithText(FilledButton, 'Log In'));
  await fillField(t, 0, email);
  await fillField(t, 1, password);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pump();
  await tapVisible(t, find.widgetWithText(FilledButton, 'Log In'));
}

Future<void> login(WidgetTester t, String email, String password) async {
  await submitLogin(t, email, password);
  await waitFor(t, find.byType(HomeScreen));
}

Future<void> submitRegister(WidgetTester t, String email, String password) async {
  await waitFor(t, find.byType(WelcomeScreen));
  await tapVisible(t, find.widgetWithText(FilledButton, 'Sign Up'));
  await fillField(t, 0, 'ST Temporary User');
  await fillField(t, 1, email);
  await fillField(t, 2, password);
  await fillField(t, 3, password);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pump();
  await tapVisible(t, find.widgetWithText(FilledButton, 'Sign Up'));
}

Future<void> openProfile(WidgetTester t) async {
  await tapVisible(t, find.bySemanticsLabel('Profile').hitTestable());
}

Future<void> logout(WidgetTester t, ProviderContainer c) async {
  await openProfile(t);
  await logoutFromProfile(t, c);
}

Future<void> logoutFromProfile(WidgetTester t, ProviderContainer c) async {
  await tapVisible(t, find.text('Log Out').hitTestable());
  await tapVisible(t, find.widgetWithText(FilledButton, 'Log Out'));
  await waitFor(t, find.byType(WelcomeScreen));
  expect(c.read(appSessionProvider).isAuthenticated, isFalse);
}
