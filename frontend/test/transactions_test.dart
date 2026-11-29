import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/transactions/data/models/transaction.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_filter.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_page.dart';
import 'package:finmate_app/features/transactions/data/transactions_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_detail_screen.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('Transaction API contracts', () {
    test(
      'strictly unwraps data.transaction and reservation warnings',
      () async {
        final repository = ApiTransactionsRepository(
          _client(
            (options) => {
              'success': true,
              'data': {
                'transaction': _json(),
                'reservation_warnings': [
                  {
                    'account_id': 1,
                    'current_balance': '100.00',
                    'reserved_balance': '120.00',
                    'available_balance': '-20.00',
                    'reservation_shortfall': '20.00',
                  },
                ],
              },
            },
          ),
        );
        final result = await repository.createTransaction(const {});
        expect(result.transaction.id, 7);
        expect(result.transaction.amount, '685000.49');
        expect(result.warnings.single.availableBalance, '-20.00');
      },
    );

    test('rejects malformed successful detail envelope', () async {
      final repository = ApiTransactionsRepository(
        _client((_) => {'success': true, 'data': _json()}),
      );
      await expectLater(repository.getTransaction(7), throwsFormatException);
    });

    test('parses nullable fields and transfer destination', () {
      final income = Transaction.fromJson(
        _json()
          ..['category_id'] = null
          ..['note'] = null
          ..['location'] = null
          ..['image'] = null,
      );
      final transfer = Transaction.fromJson(
        _json()
          ..['transaction_type'] = 'TRANSFER'
          ..['category_id'] = null
          ..['destination_account_id'] = 2,
      );
      expect(income.note, isNull);
      expect(transfer.destinationAccountId, 2);
      expect(transfer.type, TransactionType.transfer);
    });

    test('parses list pagination and rejects unknown enums', () {
      final page = TransactionPage.fromJson({
        'transactions': [_json()],
        'pagination': {
          'current_page': 1,
          'per_page': 15,
          'total': 16,
          'last_page': 2,
        },
      });
      expect(page.pagination.hasMore, isTrue);
      expect(
        () => Transaction.fromJson(_json()..['status'] = 'PENDING'),
        throwsFormatException,
      );
    });

    test('business date boundaries preserve Vietnam calendar day', () {
      final day = DateTime(2027, 1, 1);
      expect(BusinessDate.startUtc(day), DateTime.utc(2026, 12, 31, 17));
      expect(
        BusinessDate.endUtc(day),
        DateTime.utc(2027, 1, 1, 16, 59, 59, 999, 999),
      );
      expect(BusinessDate.displayDate(DateTime.utc(2026, 12, 31, 17)).day, 1);
    });

    test(
      'create and patch payloads omit prohibited and transfer category fields',
      () {
        final expense = TransactionDraft(
          type: TransactionType.expense,
          amount: '10.25',
          accountId: 1,
          categoryId: 3,
          date: DateTime(2026, 10, 29),
        );
        final transfer = expense.copyWith(
          type: TransactionType.transfer,
          destinationAccountId: 2,
          clearCategory: true,
        );
        expect(expense.createPayload()['category_id'], 3);
        expect(transfer.createPayload(), isNot(contains('category_id')));
        expect(transfer.createPayload()['destination_account_id'], 2);
        expect(transfer.createPayload(), isNot(contains('status')));
        final changed =
            TransactionDraft.fromTransaction(Transaction.fromJson(_json()))
                .copyWith(note: 'Changed')
                .changedPayload(Transaction.fromJson(_json()));
        expect(changed, {'note': 'Changed'});
        expect(changed, isNot(contains('transaction_type')));
      },
    );
  });

  group('Transactions controller safety', () {
    test('paginates with deduplication', () async {
      final repo = _FakeRepository(
        pages: {
          1: _page([_transaction(1)], page: 1, last: 2),
          2: _page([_transaction(1), _transaction(2)], page: 2, last: 2),
        },
      );
      final container = ProviderContainer(
        overrides: [transactionsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      await container.read(transactionsControllerProvider.notifier).load();
      await container.read(transactionsControllerProvider.notifier).loadMore();
      expect(
        container.read(transactionsControllerProvider).items.map((e) => e.id),
        [1, 2],
      );
    });

    test('filter change ignores stale response', () async {
      final first = Completer<TransactionPage>();
      final second = Completer<TransactionPage>();
      final repo = _DeferredRepository(first, second);
      final container = ProviderContainer(
        overrides: [transactionsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final controller = container.read(
        transactionsControllerProvider.notifier,
      );
      final old = controller.load();
      final changed = controller.changeFilter(
        const TransactionFilter(type: TransactionType.income),
      );
      second.complete(_page([_transaction(2, type: TransactionType.income)]));
      await changed;
      first.complete(_page([_transaction(1)]));
      await old;
      expect(container.read(transactionsControllerProvider).items.single.id, 2);
    });

    test('409 422 and network ambiguity preserve draft', () async {
      for (final error in <Object>[
        const ConflictApiException('Conflict'),
        const ValidationApiException('Invalid', {
          'amount': ['Required'],
        }),
        const NetworkApiException(),
      ]) {
        final repo = _FakeRepository(mutationError: error);
        final container = ProviderContainer(
          overrides: [transactionsRepositoryProvider.overrideWithValue(repo)],
        );
        final controller = container.read(transactionMutationProvider.notifier);
        final draft = TransactionDraft(
          amount: '12',
          accountId: 1,
          categoryId: 3,
          date: DateTime(2026),
        );
        controller.updateDraft(draft);
        await controller.create();
        final state = container.read(transactionMutationProvider);
        expect(state.draft.amount, '12');
        expect(state.isOutcomeUnknown, error is NetworkApiException);
        container.dispose();
      }
    });

    test('cancelled transaction cannot call DELETE', () async {
      final repo = _FakeRepository();
      final container = ProviderContainer(
        overrides: [transactionsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final cancelled = _transaction(1, status: TransactionStatus.cancelled);
      expect(
        await container
            .read(transactionMutationProvider.notifier)
            .cancel(cancelled),
        isFalse,
      );
      expect(repo.cancelledIds, isEmpty);
    });
  });

  group('Responsive transaction UI', () {
    for (final size in const [Size(360, 800), Size(393, 852), Size(412, 917)]) {
      testWidgets('list renders at ${size.width}x${size.height}', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              transactionsRepositoryProvider.overrideWithValue(
                _FakeRepository(
                  pages: {
                    1: _page([_transaction(1)]),
                  },
                ),
              ),
              transactionLookupsProvider.overrideWith((_) async => _lookups()),
            ],
            child: MaterialApp(
              theme: FinMateTheme.light(),
              home: const TransactionsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('add-transaction')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('transfer form excludes selected source and has no category', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsRepositoryProvider.overrideWithValue(_FakeRepository()),
            transactionLookupsProvider.overrideWith((_) async => _lookups()),
          ],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: const TransactionFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer'));
      await tester.pumpAndSettle();
      expect(find.text('Destination Account'), findsOneWidget);
      expect(
        find.byKey(const Key('transaction-category-selector')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'category picker expands hierarchy and preserves real child id',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              transactionsRepositoryProvider.overrideWithValue(
                _FakeRepository(),
              ),
              transactionLookupsProvider.overrideWith((_) async => _lookups()),
            ],
            child: MaterialApp(
              theme: FinMateTheme.light(),
              home: const TransactionFormScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('transaction-category-selector')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Food'), findsOneWidget);
        expect(find.text('Dining Out'), findsNothing);
        expect(find.textContaining('Tap arrow to view'), findsNothing);
        await tester.tap(find.byKey(const Key('category-expand-3')));
        await tester.pumpAndSettle();
        expect(find.text('Dining Out'), findsOneWidget);
        await tester.tap(find.text('Dining Out'));
        await tester.pumpAndSettle();
        expect(find.text('Food > Dining Out'), findsOneWidget);
        expect(
          ProviderScope.containerOf(
            tester.element(find.byType(TransactionFormScreen)),
          ).read(transactionMutationProvider).draft.categoryId,
          5,
        );
      },
    );

    testWidgets('account picker distinguishes bank accounts and cash', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsRepositoryProvider.overrideWithValue(_FakeRepository()),
            transactionLookupsProvider.overrideWith((_) async => _lookups()),
          ],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: const TransactionFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('account-selector-source-account')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cash'), findsOneWidget);
      expect(find.text('Bank · Savings'), findsOneWidget);
      expect(find.text('Savings Account · ••••123'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('category search finds a child with parent context', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsRepositoryProvider.overrideWithValue(_FakeRepository()),
            transactionLookupsProvider.overrideWith((_) async => _lookups()),
          ],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: const TransactionFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transaction-category-selector')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('category-search')),
        'dining',
      );
      await tester.pumpAndSettle();
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Dining Out'), findsOneWidget);
      expect(find.text('Salary'), findsNothing);
      await tester.tap(find.text('Dining Out'));
      await tester.pumpAndSettle();
      expect(find.text('Food > Dining Out'), findsOneWidget);
    });

    testWidgets('successful create returns to transactions list', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/transactions/new',
        routes: [
          GoRoute(
            path: '/transactions/new',
            builder: (_, _) => const TransactionFormScreen(),
          ),
          GoRoute(
            path: '/transactions',
            builder: (_, _) =>
                const Scaffold(body: Text('Transactions list destination')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsRepositoryProvider.overrideWithValue(_FakeRepository()),
            transactionLookupsProvider.overrideWith((_) async => _lookups()),
          ],
          child: MaterialApp.router(
            theme: FinMateTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('transaction-amount')),
        '1000',
      );
      await tester.tap(
        find.byKey(const Key('account-selector-source-account')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cash').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transaction-category-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use Food'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const Key('transaction-form-scroll')),
        const Offset(0, -700),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Expense'));
      await tester.pumpAndSettle();
      expect(find.text('Transactions list destination'), findsOneWidget);
      expect(find.text('Transaction Details'), findsNothing);
    });

    testWidgets('direct transaction detail back falls back to list', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/transactions/7',
        routes: [
          GoRoute(
            path: '/transactions/:id',
            builder: (_, state) => TransactionDetailScreen(
              transactionId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/transactions',
            builder: (_, _) =>
                const Scaffold(body: Text('Transactions list destination')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsRepositoryProvider.overrideWithValue(_FakeRepository()),
            transactionLookupsProvider.overrideWith((_) async => _lookups()),
          ],
          child: MaterialApp.router(
            theme: FinMateTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Transaction Details'), findsOneWidget);
      await tester.tap(find.byType(IconButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Transactions list destination'), findsOneWidget);
    });

    testWidgets('edit renders immutable type and retains draft', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsRepositoryProvider.overrideWithValue(_FakeRepository()),
            transactionLookupsProvider.overrideWith((_) async => _lookups()),
          ],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: TransactionFormScreen(transaction: _transaction(7)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('transaction-type-read-only')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('transaction-type-selector')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('transaction-note')),
        'Preserved draft',
      );
      await tester.pump();
      expect(find.text('Preserved draft'), findsOneWidget);
    });
  });
}

ApiClient _client(Map<String, dynamic> Function(RequestOptions) data) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response(
            requestOptions: options,
            statusCode: options.method == 'POST' ? 201 : 200,
            data: data(options),
          ),
        ),
      ),
    );
  return ApiClient(dio);
}

Map<String, dynamic> _json() => {
  'transaction_id': 7,
  'account_id': 1,
  'category_id': 3,
  'transaction_type': 'EXPENSE',
  'amount': '685000.49',
  'transaction_date': '2026-10-28T00:00:00.000000Z',
  'note': 'Lunch',
  'location': null,
  'image': null,
  'destination_account_id': null,
  'status': 'COMPLETED',
};

Transaction _transaction(
  int id, {
  TransactionType type = TransactionType.expense,
  TransactionStatus status = TransactionStatus.completed,
}) => Transaction.fromJson(
  _json()
    ..['transaction_id'] = id
    ..['transaction_type'] = type.wireValue
    ..['status'] = status.wireValue
    ..['category_id'] = type == TransactionType.transfer ? null : 3
    ..['destination_account_id'] = type == TransactionType.transfer ? 2 : null,
);

TransactionPage _page(List<Transaction> items, {int page = 1, int last = 1}) =>
    TransactionPage(
      items: items,
      pagination: TransactionPagination(
        currentPage: page,
        perPage: 15,
        total: items.length,
        lastPage: last,
      ),
    );

class _FakeRepository implements TransactionsRepository {
  _FakeRepository({this.pages = const {}, this.mutationError});
  final Map<int, TransactionPage> pages;
  final Object? mutationError;
  final List<int> cancelledIds = [];
  @override
  Future<TransactionPage> getTransactions(
    TransactionFilter filter,
    int page,
  ) async => pages[page] ?? _page([]);
  @override
  Future<Transaction> getTransaction(int id) async => _transaction(id);
  @override
  Future<TransactionMutationResult> createTransaction(
    Map<String, dynamic> payload,
  ) async {
    if (mutationError != null) throw mutationError!;
    return TransactionMutationResult(transaction: _transaction(9));
  }

  @override
  Future<TransactionMutationResult> updateTransaction(
    int id,
    Map<String, dynamic> payload,
  ) async {
    if (mutationError != null) throw mutationError!;
    return TransactionMutationResult(transaction: _transaction(id));
  }

  @override
  Future<void> cancelTransaction(int id) async {
    cancelledIds.add(id);
    if (mutationError != null) throw mutationError!;
  }
}

class _DeferredRepository extends _FakeRepository {
  _DeferredRepository(this.first, this.second);
  final Completer<TransactionPage> first;
  final Completer<TransactionPage> second;
  var calls = 0;
  @override
  Future<TransactionPage> getTransactions(TransactionFilter filter, int page) =>
      calls++ == 0 ? first.future : second.future;
}

TransactionLookups _lookups() => TransactionLookups(
  accounts: {
    1: Account.fromJson({
      'account_id': 1,
      'account_name': 'Cash',
      'account_type': 'CASH',
      'bank_name': null,
      'bank_account_number': null,
      'initial_balance': '0.00',
      'current_balance': '100.00',
      'status': 'ACTIVE',
      'created_at': null,
    }),
    2: Account.fromJson({
      'account_id': 2,
      'account_name': 'Savings',
      'account_type': 'SAVINGS',
      'bank_name': 'Bank',
      'bank_account_number': '123',
      'initial_balance': '0.00',
      'current_balance': '100.00',
      'status': 'ACTIVE',
      'created_at': null,
    }),
  },
  categories: {
    3: Category.fromJson({
      'category_id': 3,
      'category_name': 'Food',
      'category_type': 'EXPENSE',
      'icon': 'food',
      'need_type': 'ESSENTIAL',
      'status': 'ACTIVE',
      'parent_category_id': null,
      'is_available_for_transactions': true,
      'children': [
        {
          'category_id': 5,
          'category_name': 'Dining Out',
          'category_type': 'EXPENSE',
          'icon': 'food',
          'need_type': 'WANT',
          'status': 'ACTIVE',
          'parent_category_id': 3,
          'is_available_for_transactions': true,
          'children': [],
        },
      ],
    }),
    5: Category.fromJson({
      'category_id': 5,
      'category_name': 'Dining Out',
      'category_type': 'EXPENSE',
      'icon': 'food',
      'need_type': 'WANT',
      'status': 'ACTIVE',
      'parent_category_id': 3,
      'is_available_for_transactions': true,
      'children': [],
    }),
    4: Category.fromJson({
      'category_id': 4,
      'category_name': 'Salary',
      'category_type': 'INCOME',
      'icon': 'saving',
      'need_type': null,
      'status': 'ACTIVE',
      'parent_category_id': null,
      'is_available_for_transactions': true,
      'children': [],
    }),
  },
);
