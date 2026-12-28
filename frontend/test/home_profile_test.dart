import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/home/presentation/providers/home_controller.dart';
import 'package:finmate_app/features/home/presentation/screens/home_screen.dart';
import 'package:finmate_app/features/profile/data/profile_repository.dart';
import 'package:finmate_app/features/profile/data/user_profile.dart';
import 'package:finmate_app/features/profile/presentation/providers/profile_controller.dart';
import 'package:finmate_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:finmate_app/features/reports/data/models/report_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('Profile API contract', () {
    test('strictly unwraps GET /users/me', () async {
      final repository = ApiProfileRepository(
        _client((options) => _profileEnvelope()),
      );
      final user = await repository.getProfile();
      expect(user.fullName, 'Nguyen Gia Linh');
      expect(user.email, 'linh@example.com');
      expect(user.hasPassword, isTrue);
    });

    test('rejects malformed HTTP 200 profile envelope', () async {
      final repository = ApiProfileRepository(
        _client((_) => {'success': true, 'data': {}}),
      );
      await expectLater(repository.getProfile(), throwsFormatException);
    });

    test('profile and password mutations send only approved fields', () async {
      final requests = <RequestOptions>[];
      final repository = ApiProfileRepository(
        _client((options) {
          requests.add(options);
          return _profileEnvelope();
        }),
      );
      await repository.updateProfile('  New Name  ');
      await repository.changePassword({
        'current_password': 'OldPassword123!',
        'password': 'NewPassword456!',
        'password_confirmation': 'NewPassword456!',
      });
      expect(requests[0].path, '/users/me');
      expect(requests[0].data, {'full_name': 'New Name'});
      expect(requests[1].path, '/users/me/password');
      expect(
        (requests[1].data as Map).keys,
        containsAll(<String>[
          'current_password',
          'password',
          'password_confirmation',
        ]),
      );
    });
  });

  test('missing or invalid password capability stays unavailable', () {
    final user = _profileEnvelope()['data']['user'] as Map<String, dynamic>;
    user.remove('has_password');
    expect(UserProfile.fromJson(user).hasPassword, isNull);
    user['has_password'] = 'true';
    expect(UserProfile.fromJson(user).hasPassword, isNull);
    user['has_password'] = false;
    expect(UserProfile.fromJson(user).hasPassword, isFalse);
  });

  test('user initials use first and last name without hardcoding', () {
    const user = UserProfile(
      id: 1,
      fullName: 'Nguyen Gia Linh',
      email: 'x@y.z',
    );
    expect(user.initials, 'NL');
  });

  testWidgets(
    'Home renders authoritative values and independent empty states',
    (tester) async {
      final state = HomeState(
        overview: const AsyncData(
          OverviewReport(
            totalCurrentBalance: '8344377.00',
            totalReservedBalance: '100000.00',
            totalAvailableBalance: '8244377.00',
          ),
        ),
        cashFlow: const AsyncData(
          CashFlowReport(
            totalIncome: '3000000.00',
            totalExpense: '225000.00',
            netCashFlow: '2775000.00',
            series: [],
            futureCount: 0,
          ),
        ),
        budget: const AsyncData(null),
        goals: const AsyncData(SavingGoalsReport([])),
        transactions: const AsyncData([]),
        upcoming: const AsyncData([]),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeControllerProvider.overrideWith(() => _HomeNotifier(state)),
            currentUserProvider.overrideWith(
              (ref) async => const UserProfile(
                id: 1,
                fullName: 'Nguyen Gia Linh',
                email: 'linh@example.com',
              ),
            ),
          ],
          child: const MaterialApp(home: HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nguyen Gia Linh'), findsOneWidget);
      expect(find.textContaining('8,344,377'), findsWidgets);
      expect(find.text('No active budget covers today.'), findsOneWidget);
      await tester.drag(
        find.byKey(const Key('home-dashboard-scroll')),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(find.text('No active saving goals.'), findsOneWidget);
      await tester.drag(
        find.byKey(const Key('home-dashboard-scroll')),
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      expect(find.text('No completed transactions yet.'), findsOneWidget);
    },
  );

  testWidgets('Profile allows password change when account has a password', (
    tester,
  ) async {
    await _pumpProfile(tester, hasPassword: true);
    await tester.pumpAndSettle();
    expect(find.text('FinMate Tester'), findsOneWidget);
    expect(find.text('tester@example.com'), findsOneWidget);
    final action = find.widgetWithText(ListTile, 'Change Password');
    expect(tester.widget<ListTile>(action).enabled, isTrue);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('Current Password'), findsOneWidget);
    expect(find.text('New Password'), findsOneWidget);
  });

  testWidgets('Profile blocks Google-only and unknown password capability', (
    tester,
  ) async {
    for (final capability in <bool?>[false, null]) {
      await _pumpProfile(tester, hasPassword: capability);
      await tester.pumpAndSettle();
      final action = find.widgetWithText(ListTile, 'Change Password');
      expect(tester.widget<ListTile>(action).enabled, isFalse);
      expect(
        find.text(
          capability == false
              ? 'This account has no password to change'
              : 'Password availability is unavailable. Refresh profile.',
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets(
    'Direct password route cannot submit without password capability',
    (tester) async {
      for (final capability in <bool?>[false, null]) {
        final router = GoRouter(
          initialLocation: '/profile/password',
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
            GoRoute(
              path: '/profile/password',
              builder: (_, _) => const ChangePasswordScreen(),
            ),
          ],
        );
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(capability),
            overrides: [
              currentUserProvider.overrideWith(
                (ref) async => UserProfile(
                  id: 2,
                  fullName: 'FinMate Tester',
                  email: 'tester@example.com',
                  hasPassword: capability,
                ),
              ),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();
        final button = find.widgetWithText(FilledButton, 'Change Password');
        await tester.ensureVisible(button);
        expect(tester.widget<FilledButton>(button).onPressed, isNull);
      }
    },
  );

  testWidgets(
    'Change Password validates, submits once, and returns on success',
    (tester) async {
      final pending = Completer<void>();
      final repository = _FakeProfileRepository(() => pending.future);
      await _pumpProfile(tester, hasPassword: true, repository: repository);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Change Password'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      final submit = find.widgetWithText(FilledButton, 'Change Password');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(find.text('This field is required.'), findsOneWidget);
      expect(repository.calls, 0);

      await tester.enterText(fields.at(0), 'OldPassword123!');
      await tester.enterText(fields.at(1), 'short');
      await tester.enterText(fields.at(2), 'different');
      await tester.tap(submit);
      await tester.pump();
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
      expect(find.text('Passwords do not match.'), findsOneWidget);
      expect(repository.calls, 0);

      await tester.enterText(fields.at(1), 'NewPassword456!');
      await tester.enterText(fields.at(2), 'NewPassword456!');
      await tester.tap(submit);
      await tester.pump();
      expect(repository.calls, 1);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      pending.complete();
      await tester.pumpAndSettle();
      expect(repository.payload, {
        'current_password': 'OldPassword123!',
        'password': 'NewPassword456!',
        'password_confirmation': 'NewPassword456!',
      });
      expect(find.widgetWithText(ListTile, 'Change Password'), findsOneWidget);
    },
  );

  testWidgets('Change Password shows field error without leaving form', (
    tester,
  ) async {
    final repository = _FakeProfileRepository(
      () => throw const ValidationApiException('Invalid', {
        'current_password': ['The current password is incorrect.'],
      }),
    );
    await _pumpProfile(tester, hasPassword: true, repository: repository);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Change Password'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'WrongPassword123!');
    await tester.enterText(fields.at(1), 'NewPassword456!');
    await tester.enterText(fields.at(2), 'NewPassword456!');
    final submit = find.widgetWithText(FilledButton, 'Change Password');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(repository.calls, 1);
    expect(find.text('The current password is incorrect.'), findsOneWidget);
    expect(find.text('Unable to change password.'), findsOneWidget);
    expect(find.text('Current Password'), findsOneWidget);
  });
}

Future<void> _pumpProfile(
  WidgetTester tester, {
  required bool? hasPassword,
  ProfileRepository? repository,
}) async {
  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: '/profile/password',
        builder: (_, _) => const ChangePasswordScreen(),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      key: ValueKey(hasPassword),
      overrides: [
        currentUserProvider.overrideWith(
          (ref) async => UserProfile(
            id: 2,
            fullName: 'FinMate Tester',
            email: 'tester@example.com',
            hasPassword: hasPassword,
          ),
        ),
        if (repository != null)
          profileRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this.response);
  final Future<void> Function() response;
  int calls = 0;
  Map<String, dynamic>? payload;

  @override
  Future<void> changePassword(Map<String, dynamic> payload) async {
    calls++;
    this.payload = payload;
    await response();
  }

  @override
  Future<UserProfile> getProfile() => throw UnimplementedError();

  @override
  Future<UserProfile> updateProfile(String fullName) =>
      throw UnimplementedError();
}

class _HomeNotifier extends HomeController {
  _HomeNotifier(this.value);
  final HomeState value;
  @override
  HomeState build() => value;
  @override
  Future<void> load({bool refresh = false}) async {}
}

ApiClient _client(Map<String, dynamic> Function(RequestOptions) response) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: response(options),
            ),
          );
        },
      ),
    );
  return ApiClient(dio);
}

Map<String, dynamic> _profileEnvelope() => {
  'success': true,
  'data': {
    'user': {
      'user_id': 1,
      'full_name': 'Nguyen Gia Linh',
      'email': 'linh@example.com',
      'has_password': true,
      'created_at': null,
      'updated_at': null,
    },
  },
  'message': 'ok',

  // Merged regression cases retained from the source test branch.

  testWidgets(
    'Profile shows real user and password action stays disabled before deploy',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith(
              (ref) async => const UserProfile(
                id: 2,
                fullName: 'FinMate Tester',
                email: 'tester@example.com',
              ),
            ),
          ],
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('FinMate Tester'), findsOneWidget);
      expect(find.text('tester@example.com'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      await tester.drag(find.byType(Scrollable), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.textContaining('disabled until'), findsOneWidget);
    }
};
