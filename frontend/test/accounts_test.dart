import 'dart:async';

import 'package:finmate_app/core/formatting/formatters.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/auth/token_storage.dart';
import 'package:finmate_app/app/router.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/accounts/data/accounts_repository.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/accounts/data/models/account_page.dart';
import 'package:finmate_app/features/accounts/data/models/account_summary.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:finmate_app/features/accounts/presentation/screens/account_detail_screen.dart';
import 'package:finmate_app/features/accounts/presentation/screens/account_form_screen.dart';
import 'package:finmate_app/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:finmate_app/features/accounts/presentation/widgets/account_widgets.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('Account contracts', () {
    test('repository unwraps the real data.account envelope', () async {
      var requests = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests++;
              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'success': true,
                    'data': {'account': _accountJson()},
                    'message': 'ok',
                  },
                ),
              );
            },
          ),
        );
      final repository = ApiAccountsRepository(ApiClient(dio));

      final account = await repository.getAccount(4);
      final created = await repository.createAccount(const {
        'account_name': 'Test',
      });
      final updated = await repository.updateAccount(4, const {
        'account_name': 'Updated',
      });

      expect(requests, 3);
      expect(account.id, 1);
      expect(created.id, 1);
      expect(updated.id, 1);
      expect(account.bankName, 'Vietcombank');
      expect(account.currentBalance, '128450000.49');
      expect(account.createdAt, DateTime.utc(2026, 10, 29));
    });

    test(
      'detail envelope supports nullable Cash fields and decimal strings',
      () async {
        final cashJson = _accountJson()
          ..['account_type'] = 'CASH'
          ..['bank_name'] = null
          ..['bank_account_number'] = null
          ..['initial_balance'] = '0.00'
          ..['current_balance'] = '0.00'
          ..['created_at'] = null;
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) => handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'success': true,
                    'data': {'account': cashJson},
                  },
                ),
              ),
            ),
          );

        final account = await ApiAccountsRepository(ApiClient(dio))
            .getAccount(1);

        expect(account.type, AccountType.cash);
        expect(account.bankName, isNull);
        expect(account.bankAccountNumber, isNull);
        expect(account.createdAt, isNull);
        expect(account.currentBalance, '0.00');
      },
    );

    test(
      'HTTP 200 with an invalid detail envelope stays a parse error',
      () async {
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) => handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {'success': true, 'data': _accountJson()},
                ),
              ),
            ),
          );

        await expectLater(
          ApiAccountsRepository(ApiClient(dio)).getAccount(4),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test('parses account, summary and pagination without floating point', () {
      final account = Account.fromJson(_accountJson());
      final page = AccountPage.fromJson({
        'accounts': [_accountJson()],
        'pagination': {
          'current_page': 1,
          'per_page': 15,
          'total': 16,
          'last_page': 2,
        },
      });
      final summary = AccountSummary.fromJson(_summaryJson());

      expect(account.currentBalance, '128450000.49');
      expect(account.type, AccountType.regular);
      expect(page.pagination.hasMore, isTrue);
      expect(summary.activeTotalBalance, '128450000.49');
    });

    test('rejects unknown enum values', () {
      expect(
        () => Account.fromJson(_accountJson()..['account_type'] = 'OTHER'),
        throwsFormatException,
      );
    });

    test('money formatting is exact at boundaries and never uses double', () {
      expect(FinMateFormatters.money('0'), '₫ 0');
      expect(FinMateFormatters.money('128450000.49'), '₫ 128,450,000');
      expect(FinMateFormatters.money('128450000.50'), '₫ 128,450,001');
      expect(
        FinMateFormatters.money('9999999999999.99'),
        '₫ 10,000,000,000,000',
      );
      expect(FinMateFormatters.money('-0.60'), '₫ -1');
    });

    test('create and edit payloads respect API rules', () {
      const draft = AccountDraft(
        name: ' Savings ',
        type: AccountType.savings,
        bankName: ' Bank ',
        bankAccountNumber: ' 1234 ',
        initialBalance: '100.00',
      );
      expect(draft.createPayload(), {
        'account_name': 'Savings',
        'account_type': 'SAVINGS',
        'bank_name': 'Bank',
        'bank_account_number': '1234',
        'initial_balance': '100.00',
      });

      final original = Account.fromJson(_accountJson());
      final changed = AccountDraft.fromAccount(original).copyWith(name: 'New');
      expect(changed.changedPayload(original), {'account_name': 'New'});
      expect(changed.changedPayload(original), isNot(contains('account_type')));
      expect(changed.changedPayload(original), isNot(contains('status')));
    });
  });

  group('Accounts controller', () {
    test('defaults to Active and paginates without duplicates', () async {
      final repository = _FakeRepository(
        pages: {
          'active-1': _page([_account(1)], page: 1, lastPage: 2),
          'active-2': _page([_account(1), _account(2)], page: 2, lastPage: 2),
        },
      );
      final container = ProviderContainer(
        overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final controller = container.read(accountsControllerProvider.notifier);
      await controller.load();
      await controller.loadMore();
      final state = container.read(accountsControllerProvider);

      expect(state.filter, AccountsFilter.active);
      expect(state.accounts.map((item) => item.id), [1, 2]);
      expect(repository.requests, ['active-1', 'active-2']);
    });

    test(
      'changing filter resets pagination and ignores stale response',
      () async {
        final active = Completer<AccountPage>();
        final inactive = Completer<AccountPage>();
        final repository = _DeferredRepository(
          active: active,
          inactive: inactive,
        );
        final container = ProviderContainer(
          overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);
        final controller = container.read(accountsControllerProvider.notifier);

        final oldRequest = controller.load(refreshSummary: false);
        final newRequest = controller.changeFilter(AccountsFilter.inactive);
        inactive.complete(_page([_account(2, status: AccountStatus.inactive)]));
        await newRequest;
        active.complete(_page([_account(1)]));
        await oldRequest;

        final state = container.read(accountsControllerProvider);
        expect(state.filter, AccountsFilter.inactive);
        expect(state.accounts.single.id, 2);
      },
    );

    test('summary failure does not replace successful list', () async {
      final repository = _FakeRepository(
        pages: {
          'active-1': _page([_account(1)]),
        },
        summaryError: const ServerApiException(),
      );
      final container = ProviderContainer(
        overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(accountsControllerProvider.notifier).load();
      await Future<void>.delayed(Duration.zero);
      final state = container.read(accountsControllerProvider);
      expect(state.status, AccountsLoadStatus.success);
      expect(state.summaryError, isA<ServerApiException>());
    });

    test('409, 422 and network ambiguity retain form draft', () async {
      for (final error in <Object>[
        const ConflictApiException('Duplicate'),
        const ValidationApiException('Invalid', {
          'bank_name': ['Required'],
        }),
        const NetworkApiException(),
      ]) {
        final repository = _FakeRepository(mutationError: error);
        final container = ProviderContainer(
          overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
        );
        final controller = container.read(accountMutationProvider.notifier);
        controller.updateDraft(const AccountDraft(name: 'Preserved'));
        await controller.create();
        final state = container.read(accountMutationProvider);
        expect(state.draft.name, 'Preserved');
        expect(state.isOutcomeUnknown, error is NetworkApiException);
        if (error is ValidationApiException) {
          expect(state.validationErrors['bank_name'], ['Required']);
        }
        container.dispose();
      }
    });

    test('cash deactivation is blocked before repository mutation', () async {
      final repository = _FakeRepository();
      final container = ProviderContainer(
        overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final cash = _account(1, type: AccountType.cash);
      await container
          .read(accountMutationProvider.notifier)
          .setStatus(cash, AccountStatus.inactive);
      expect(repository.updatedPayloads, isEmpty);
      expect(
        container.read(accountMutationProvider).error,
        isA<ConflictApiException>(),
      );
    });

    test('401 list and 404 detail remain typed API failures', () async {
      final repository = _FakeRepository(
        listError: const UnauthorizedApiException('Expired'),
        detailError: const ClientApiException('Not found', 404),
      );
      final container = ProviderContainer(
        overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container
          .read(accountsControllerProvider.notifier)
          .load(refreshSummary: false);
      expect(
        container.read(accountsControllerProvider).error,
        isA<UnauthorizedApiException>(),
      );
      final detailError = Completer<Object>();
      final detailSubscription = container.listen<AsyncValue<Account>>(
        accountDetailProvider(404),
        (_, next) {
          if (next.hasError && !detailError.isCompleted) {
            detailError.complete(next.error!);
          }
        },
        fireImmediately: true,
      );
      addTearDown(detailSubscription.close);
      await container.pump();
      await expectLater(
        detailError.future,
        completion(
          isA<ClientApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 350));
      expect(repository.detailRequests, 1);
    });

    test('successful create and deactivate invalidate list data', () async {
      final repository = _FakeRepository();
      final container = ProviderContainer(
        overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final mutation = container.read(accountMutationProvider.notifier);

      mutation.updateDraft(
        const AccountDraft(
          name: 'Savings',
          type: AccountType.savings,
          bankName: 'Bank',
          bankAccountNumber: '1234',
          initialBalance: '10.00',
        ),
      );
      await mutation.create();
      await mutation.setStatus(_account(2), AccountStatus.inactive);

      expect(repository.createdPayloads.single['account_type'], 'SAVINGS');
      expect(repository.updatedPayloads.single, {'status': 'INACTIVE'});
      expect(repository.requests, ['active-1', 'active-1']);
    });
  });

  group('Accounts responsive states', () {
    for (final size in const [Size(360, 800), Size(393, 852), Size(412, 917)]) {
      testWidgets('renders loading at ${size.width}x${size.height}', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repository = _DeferredRepository(
          active: Completer<AccountPage>(),
          inactive: Completer<AccountPage>(),
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              accountsRepositoryProvider.overrideWithValue(repository),
            ],
            child: MaterialApp(
              theme: FinMateTheme.light(),
              home: const AccountsScreen(),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(AccountsScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Account detail widgets', () {
    testWidgets('renders Bank detail from provider success', (tester) async {
      final repository = _FakeRepository(detailAccount: _account(4));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: const AccountDetailScreen(accountId: 4),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.detailRequests, 1);
      expect(find.textContaining('Vietcombank'), findsOneWidget);
      expect(find.textContaining('···· 8899'), findsOneWidget);
      expect(find.text('Account Number'), findsNothing);
      expect(find.text('₫ 128,450,000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Cash detail without bank fields', (tester) async {
      final repository = _FakeRepository(
        detailAccount: _account(1, type: AccountType.cash),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: const AccountDetailScreen(accountId: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CASH'), findsOneWidget);
      expect(find.text('Bank Name'), findsNothing);
      expect(find.text('Account Number'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows network error once without automatic request loop', (
      tester,
    ) async {
      final repository = _FakeRepository(
        detailError: const NetworkApiException(),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: const AccountDetailScreen(accountId: 4),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Couldn’t load account'), findsOneWidget);
      expect(repository.detailRequests, 1);
    });

    testWidgets('back navigation returns to the previous screen', (
      tester,
    ) async {
      final repository = _FakeRepository(detailAccount: _account(4));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountsRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AccountDetailScreen(accountId: 4),
                    ),
                  ),
                  child: const Text('Open detail'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open detail'));
      await tester.pumpAndSettle();
      expect(find.text('Account Details'), findsOneWidget);

      await tester.tap(find.byType(IconButton).first);
      await tester.pumpAndSettle();

      expect(find.text('Open detail'), findsOneWidget);
    });
  });

  group('Account form account type', () {
    testWidgets('Create starts at REGULAR and can rebuild as SAVINGS', (
      tester,
    ) async {
      await _pumpAccountForm(tester);

      var dropdown = tester.widget<DropdownButtonFormField<AccountType>>(
        find.byKey(const Key('account-type-dropdown')),
      );
      expect(dropdown.initialValue, AccountType.regular);

      await tester.tap(find.byKey(const Key('account-type-dropdown')));
      await tester.pumpAndSettle();
      expect(find.text('Regular Bank Account'), findsWidgets);
      expect(find.text('Savings Account'), findsOneWidget);
      expect(find.text('Cash Account'), findsNothing);
      await tester.tap(find.text('Savings Account').last);
      await tester.pumpAndSettle();

      dropdown = tester.widget<DropdownButtonFormField<AccountType>>(
        find.byKey(const Key('account-type-dropdown')),
      );
      expect(dropdown.initialValue, AccountType.savings);
      expect(tester.takeException(), isNull);
    });

    for (final type in AccountType.values) {
      testWidgets('Edit ${type.wireValue} renders immutable account type', (
        tester,
      ) async {
        final account = _account(4, type: type);
        await _pumpAccountForm(tester, account: account);

        expect(find.byKey(const Key('account-type-dropdown')), findsNothing);
        expect(find.byKey(const Key('account-type-read-only')), findsOneWidget);
        expect(find.text(type.wireValue), findsOneWidget);
        expect(find.text('Cannot be changed.'), findsOneWidget);
        if (type == AccountType.cash) {
          expect(find.text('Bank Name'), findsNothing);
          expect(find.text('Account Number'), findsNothing);
        } else {
          expect(find.text('Bank Name'), findsOneWidget);
          expect(find.text('Account Number'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Edit rebuild preserves entered draft', (tester) async {
      await _pumpAccountForm(tester, account: _account(4));
      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'Draft name');
      await tester.pump();

      expect(find.text('Draft name'), findsOneWidget);
      expect(find.byKey(const Key('account-type-read-only')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Account navigation', () {
    testWidgets('direct Add Account route supports UI and system Back', (
      tester,
    ) async {
      final repository = _FakeRepository();
      final router = await _pumpAccountRoute(
        tester,
        repository,
        '/accounts/new',
      );
      expect(find.text('Add Account'), findsWidgets);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/accounts');
      expect(repository.createdPayloads, isEmpty);

      router.go('/accounts/new');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/accounts');
      expect(repository.createdPayloads, isEmpty);
    });

    testWidgets('Add Account opened from list returns to list', (tester) async {
      final repository = _FakeRepository();
      final router = await _pumpAccountRoute(tester, repository, '/accounts');
      await tester.tap(find.text('+ Add Account'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountFormScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/accounts');
      expect(find.byType(AccountsScreen), findsOneWidget);
      expect(repository.createdPayloads, isEmpty);
    });

    testWidgets('successful create opens one detail above Accounts', (
      tester,
    ) async {
      final repository = _FakeRepository();
      final router = await _pumpAccountRoute(
        tester,
        repository,
        '/accounts/new',
      );
      await tester.enterText(find.byType(TextFormField).at(0), 'Savings');
      await tester.enterText(find.byType(TextFormField).at(1), 'Bank');
      await tester.enterText(find.byType(TextFormField).at(2), '1234');
      await tester.enterText(find.byType(TextFormField).at(3), '10');
      tester.testTextInput.hide();
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FinMateActionButton, 'Add Account');
      expect(submit, findsOneWidget);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(repository.createdPayloads, hasLength(1));
      expect(router.routeInformationProvider.value.uri.path, '/accounts/99');
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/accounts');
      expect(find.byType(AccountsScreen), findsOneWidget);
    });
  });
}

Future<GoRouter> _pumpAccountRoute(
  WidgetTester tester,
  _FakeRepository repository,
  String location,
) async {
  final session = AppSession(_MemoryTokenStorage());
  await session.establish('test-token');
  final container = ProviderContainer(
    overrides: [
      appSessionProvider.overrideWithValue(session),
      accountsRepositoryProvider.overrideWithValue(repository),
    ],
  );
  final router = container.read(routerProvider);
  router.go(location);
  addTearDown(() {
    container.dispose();
    session.dispose();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: FinMateTheme.light(),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

class _MemoryTokenStorage implements TokenStorage {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String token) async {}
  @override
  Future<void> clear() async {}
}

Future<void> _pumpAccountForm(WidgetTester tester, {Account? account}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountsRepositoryProvider.overrideWithValue(_FakeRepository()),
      ],
      child: MaterialApp(
        theme: FinMateTheme.light(),
        home: AccountFormScreen(account: account),
      ),
    ),
  );
  await tester.pump();
}

class _FakeRepository implements AccountsRepository {
  _FakeRepository({
    this.pages = const {},
    this.summaryError,
    this.mutationError,
    this.listError,
    this.detailError,
    this.detailAccount,
  });
  final Map<String, AccountPage> pages;
  final Object? summaryError;
  final Object? mutationError;
  final Object? listError;
  final Object? detailError;
  final Account? detailAccount;
  int detailRequests = 0;
  final List<String> requests = [];
  final List<Map<String, dynamic>> createdPayloads = [];
  final List<Map<String, dynamic>> updatedPayloads = [];

  @override
  Future<AccountPage> getAccounts({
    required AccountsFilter filter,
    required int page,
    int perPage = 15,
  }) async {
    if (listError != null) throw listError!;
    final key = '${filter.name}-$page';
    requests.add(key);
    return pages[key] ?? _page([]);
  }

  @override
  Future<AccountSummary> getSummary() async {
    if (summaryError != null) throw summaryError!;
    return AccountSummary.fromJson(_summaryJson());
  }

  @override
  Future<Account> getAccount(int id) async {
    detailRequests++;
    if (detailError != null) throw detailError!;
    return detailAccount ?? _account(id);
  }

  @override
  Future<Account> createAccount(Map<String, dynamic> payload) async {
    createdPayloads.add(payload);
    if (mutationError != null) throw mutationError!;
    return _account(99);
  }

  @override
  Future<Account> updateAccount(int id, Map<String, dynamic> payload) async {
    updatedPayloads.add(payload);
    if (mutationError != null) throw mutationError!;
    return _account(id);
  }
}

class _DeferredRepository extends _FakeRepository {
  _DeferredRepository({required this.active, required this.inactive});
  final Completer<AccountPage> active;
  final Completer<AccountPage> inactive;

  @override
  Future<AccountPage> getAccounts({
    required AccountsFilter filter,
    required int page,
    int perPage = 15,
  }) => filter == AccountsFilter.inactive ? inactive.future : active.future;
}

Account _account(
  int id, {
  AccountType type = AccountType.regular,
  AccountStatus status = AccountStatus.active,
}) => Account.fromJson(
  _accountJson()
    ..['account_id'] = id
    ..['account_type'] = type.wireValue
    ..['status'] = status.wireValue
    ..['bank_name'] = type == AccountType.cash ? null : 'Vietcombank'
    ..['bank_account_number'] = type == AccountType.cash ? null : '12348899',
);

AccountPage _page(List<Account> accounts, {int page = 1, int lastPage = 1}) =>
    AccountPage(
      accounts: accounts,
      pagination: AccountPagination(
        currentPage: page,
        perPage: 15,
        total: accounts.length,
        lastPage: lastPage,
      ),
    );

Map<String, dynamic> _accountJson() => {
  'account_id': 1,
  'account_name': 'Primary Checking',
  'account_type': 'REGULAR',
  'bank_name': 'Vietcombank',
  'bank_account_number': '12348899',
  'initial_balance': '100000000.00',
  'current_balance': '128450000.49',
  'status': 'ACTIVE',
  'created_at': '2026-10-29T00:00:00Z',
};

Map<String, dynamic> _summaryJson() => {
  'total_balance': '128450000.49',
  'active_total_balance': '128450000.49',
  'all_total_balance': '128450000.49',
  'cash_balance': '8450000.00',
  'bank_balance': '120000000.49',
  'accounts_count': 2,
  'all_accounts_count': 2,
};
