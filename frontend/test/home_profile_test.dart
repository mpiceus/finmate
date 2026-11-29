import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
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

void main() {
  group('Profile API contract', () {
    test('strictly unwraps GET /users/me', () async {
      final repository = ApiProfileRepository(
        _client((options) => _profileEnvelope()),
      );
      final user = await repository.getProfile();
      expect(user.fullName, 'Nguyen Gia Linh');
      expect(user.email, 'linh@example.com');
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
    },
  );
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
      'created_at': null,
      'updated_at': null,
    },
  },
  'message': 'ok',
};
