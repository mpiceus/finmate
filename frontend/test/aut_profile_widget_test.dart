import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finmate_app/core/config/app_config.dart';
import 'package:finmate_app/features/profile/data/user_profile.dart';
import 'package:finmate_app/features/profile/presentation/providers/profile_controller.dart';
import 'package:finmate_app/features/profile/presentation/screens/profile_screens.dart';

class SpyProfile extends ProfileMutationController {
  int calls = 0;
  @override
  Future<UserProfile?> update(String fullName) async {
    calls++;
    return null;
  }
}
class SpyPassword extends PasswordMutationController {
  int calls = 0;
  @override
  Future<bool> change({required String currentPassword, required String password,
    required String confirmation}) async {
    calls++;
    return false;
  }
}
Future<void> mount(WidgetTester t, Widget screen, SpyProfile profile, SpyPassword password) async {
  await t.binding.setSurfaceSize(const Size(412, 1100));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(ProviderScope(overrides: [
    currentUserProvider.overrideWith((ref) async => const UserProfile(id: 1, fullName: 'An', email: 'a@example.com')),
    profileMutationProvider.overrideWith(() => profile),
    passwordMutationProvider.overrideWith(() => password),
  ], child: MaterialApp(home: screen)));
  await t.pumpAndSettle();
}
void main() {
  testWidgets('TC-UT-AUT-031 whitespace name', (t) async {
    final spy = SpyProfile();
    await mount(t, const EditProfileScreen(), spy, SpyPassword());
    await t.enterText(find.byKey(const Key('profile-full-name')), '   ');
    await t.tap(find.byKey(const Key('save-profile')));
    await t.pumpAndSettle();
    expect(find.text('Full name is required.'), findsOneWidget);
    expect(spy.calls, 0);
  });
  testWidgets('TC-UT-AUT-032 email immutable', (t) async {
    final spy = SpyProfile();
    await mount(t, const EditProfileScreen(), spy, SpyPassword());
    final email = find.byType(EditableText).at(1);
    expect(t.widget<EditableText>(email).readOnly, isTrue);
    expect(t.widget<EditableText>(email).controller.text, 'a@example.com');
    expect(spy.calls, 0);
  });
  for (final (id, current, password, confirmation, error) in [
    ('033', '', 'NewPass1', 'NewPass1', 'This field is required.'),
    ('034', 'OldPass1', 'NewPas1', 'NewPas1', 'Use at least 8 characters.'),
    ('035', 'OldPass1', 'NewPass1', 'NewPass2', 'Passwords do not match.'),
  ]) {
    testWidgets('TC-UT-AUT-$id password validation', (t) async {
      expect(AppConfig.passwordChangeEnabled, isTrue, reason: 'Run with --dart-define=ENABLE_PASSWORD_CHANGE=true');
      final spy = SpyPassword();
      await mount(t, const ChangePasswordScreen(), SpyProfile(), spy);
      final values = [current, password, confirmation];
      for (var i = 0; i < values.length; i++) {
        await t.enterText(find.byType(TextFormField).at(i), values[i]);
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pump();
      final button = find.widgetWithText(FilledButton, 'Change Password');
      await t.ensureVisible(button);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.text(error), findsOneWidget);
      expect(spy.calls, 0);
    });
  }
}
