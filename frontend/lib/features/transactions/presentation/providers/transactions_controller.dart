import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../accounts/data/models/account.dart';
import '../../../accounts/presentation/providers/accounts_controller.dart';
import '../../../categories/data/categories_repository.dart';
import '../../../categories/data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/models/transaction_filter.dart';
import '../../data/models/transaction_page.dart';
import '../../data/transactions_repository.dart';
import '../../../budgets/presentation/providers/budgets_controller.dart';
import '../../../reports/presentation/providers/analytics_controller.dart';
import '../../../recurring/presentation/providers/recurring_controller.dart';
import '../../../home/presentation/providers/home_controller.dart';

enum TransactionsLoadStatus { initial, loading, success, empty, error }

class TransactionsState {
  const TransactionsState({
    this.filter = const TransactionFilter(),
    this.status = TransactionsLoadStatus.initial,
    this.items = const [],
    this.pagination,
    this.error,
    this.isLoadingMore = false,
  });
  final TransactionFilter filter;
  final TransactionsLoadStatus status;
  final List<Transaction> items;
  final TransactionPagination? pagination;
  final Object? error;
  final bool isLoadingMore;
  bool get canLoadMore => pagination?.hasMore == true && !isLoadingMore;
}

final transactionsControllerProvider =
    NotifierProvider<TransactionsController, TransactionsState>(
      TransactionsController.new,
    );

class TransactionsController extends Notifier<TransactionsState> {
  int _generation = 0;
  @override
  TransactionsState build() => const TransactionsState();

  Future<void> load() async {
    final generation = ++_generation;
    final filter = state.filter;
    state = TransactionsState(
      filter: filter,
      status: TransactionsLoadStatus.loading,
    );
    try {
      final page = await ref
          .read(transactionsRepositoryProvider)
          .getTransactions(filter, 1);
      if (generation != _generation) return;
      state = TransactionsState(
        filter: filter,
        status: page.items.isEmpty
            ? TransactionsLoadStatus.empty
            : TransactionsLoadStatus.success,
        items: page.items,
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = TransactionsState(
        filter: filter,
        status: TransactionsLoadStatus.error,
        error: error,
      );
    }
  }

  Future<void> changeFilter(TransactionFilter filter) async {
    _generation++;
    state = TransactionsState(filter: filter);
    await load();
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final generation = _generation;
    final snapshot = state;
    state = TransactionsState(
      filter: snapshot.filter,
      status: snapshot.status,
      items: snapshot.items,
      pagination: snapshot.pagination,
      isLoadingMore: true,
    );
    try {
      final page = await ref
          .read(transactionsRepositoryProvider)
          .getTransactions(
            snapshot.filter,
            snapshot.pagination!.currentPage + 1,
          );
      if (generation != _generation) return;
      final unique = <int, Transaction>{
        for (final item in snapshot.items) item.id: item,
      };
      for (final item in page.items) {
        unique[item.id] = item;
      }
      state = TransactionsState(
        filter: snapshot.filter,
        status: TransactionsLoadStatus.success,
        items: unique.values.toList(growable: false),
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = TransactionsState(
        filter: snapshot.filter,
        status: snapshot.status,
        items: snapshot.items,
        pagination: snapshot.pagination,
        error: error,
      );
    }
  }
}

final transactionDetailProvider = FutureProvider.autoDispose
    .family<Transaction, int>(
      (ref, id) => ref.watch(transactionsRepositoryProvider).getTransaction(id),
      retry: (_, _) => null,
    );

class TransactionLookups {
  const TransactionLookups({required this.accounts, required this.categories});
  final Map<int, Account> accounts;
  final Map<int, Category> categories;
  String accountName(int id) => accounts[id]?.name ?? 'Account #$id';
  String categoryName(int id) => categories[id]?.name ?? 'Category #$id';
}

final transactionLookupsProvider = FutureProvider<TransactionLookups>((
  ref,
) async {
  final categoryRepo = ref.watch(categoriesRepositoryProvider);
  final accounts = await ref.watch(accountLookupProvider.future);
  final roots = await Future.wait([
    categoryRepo.getTree(type: CategoryType.income),
    categoryRepo.getTree(type: CategoryType.expense),
  ]);
  final categories = <int, Category>{};
  void addAll(List<Category> items) {
    for (final item in items) {
      categories[item.id] = item;
      addAll(item.children);
    }
  }

  for (final tree in roots) {
    addAll(tree);
  }
  return TransactionLookups(accounts: accounts, categories: categories);
});

class TransactionDraft {
  const TransactionDraft({
    this.type = TransactionType.expense,
    this.amount = '',
    this.accountId,
    this.categoryId,
    this.destinationAccountId,
    this.date,
    this.note = '',
    this.location = '',
    this.image = '',
  });
  factory TransactionDraft.fromTransaction(Transaction value) =>
      TransactionDraft(
        type: value.type,
        amount: value.amount,
        accountId: value.accountId,
        categoryId: value.categoryId,
        destinationAccountId: value.destinationAccountId,
        date: BusinessDate.displayDate(value.date),
        note: value.note ?? '',
        location: value.location ?? '',
        image: value.image ?? '',
      );
  final TransactionType type;
  final String amount;
  final int? accountId;
  final int? categoryId;
  final int? destinationAccountId;
  final DateTime? date;
  final String note;
  final String location;
  final String image;

  TransactionDraft copyWith({
    TransactionType? type,
    String? amount,
    int? accountId,
    int? categoryId,
    int? destinationAccountId,
    DateTime? date,
    String? note,
    String? location,
    String? image,
    bool clearCategory = false,
    bool clearDestination = false,
  }) => TransactionDraft(
    type: type ?? this.type,
    amount: amount ?? this.amount,
    accountId: accountId ?? this.accountId,
    categoryId: clearCategory ? null : categoryId ?? this.categoryId,
    destinationAccountId: clearDestination
        ? null
        : destinationAccountId ?? this.destinationAccountId,
    date: date ?? this.date,
    note: note ?? this.note,
    location: location ?? this.location,
    image: image ?? this.image,
  );

  Map<String, dynamic> createPayload() => {
    'transaction_type': type.wireValue,
    'amount': amount.trim(),
    'account_id': accountId,
    'transaction_date': BusinessDate.serialize(date!),
    if (type != TransactionType.transfer) 'category_id': categoryId,
    if (type == TransactionType.transfer)
      'destination_account_id': destinationAccountId,
    if (note.trim().isNotEmpty) 'note': note.trim(),
    if (location.trim().isNotEmpty) 'location': location.trim(),
    if (image.trim().isNotEmpty) 'image': image.trim(),
  };

  Map<String, dynamic> changedPayload(Transaction original) {
    final current = createPayload()..remove('transaction_type');
    final old = TransactionDraft.fromTransaction(original).createPayload()
      ..remove('transaction_type');
    return {
      for (final entry in current.entries)
        if (old[entry.key] != entry.value) entry.key: entry.value,
    };
  }
}

class TransactionMutationState {
  const TransactionMutationState({
    this.draft = const TransactionDraft(),
    this.isSubmitting = false,
    this.error,
    this.validationErrors = const {},
    this.isOutcomeUnknown = false,
    this.result,
  });
  final TransactionDraft draft;
  final bool isSubmitting;
  final Object? error;
  final Map<String, List<String>> validationErrors;
  final bool isOutcomeUnknown;
  final TransactionMutationResult? result;
}

final transactionMutationProvider =
    NotifierProvider<TransactionMutationController, TransactionMutationState>(
      TransactionMutationController.new,
    );

class TransactionMutationController extends Notifier<TransactionMutationState> {
  @override
  TransactionMutationState build() => const TransactionMutationState();
  void startCreate([TransactionType type = TransactionType.expense]) =>
      state = TransactionMutationState(
        draft: TransactionDraft(type: type, date: DateTime.now()),
      );
  void startEdit(Transaction value) => state = TransactionMutationState(
    draft: TransactionDraft.fromTransaction(value),
  );
  void updateDraft(TransactionDraft value) => state = TransactionMutationState(
    draft: value,
    validationErrors: state.validationErrors,
  );

  Future<TransactionMutationResult?> create() => _mutate(
    () => ref
        .read(transactionsRepositoryProvider)
        .createTransaction(state.draft.createPayload()),
  );
  Future<TransactionMutationResult?> edit(Transaction original) {
    final payload = state.draft.changedPayload(original);
    if (payload.isEmpty) {
      return Future.value(TransactionMutationResult(transaction: original));
    }
    return _mutate(
      () => ref
          .read(transactionsRepositoryProvider)
          .updateTransaction(original.id, payload),
    );
  }

  Future<bool> cancel(Transaction value) async {
    if (value.isCancelled || state.isSubmitting) return false;
    final draft = state.draft;
    state = TransactionMutationState(draft: draft, isSubmitting: true);
    try {
      await ref
          .read(transactionsRepositoryProvider)
          .cancelTransaction(value.id);
      state = TransactionMutationState(draft: draft);
      _invalidate(value);
      return true;
    } on NetworkApiException catch (error) {
      state = TransactionMutationState(
        draft: draft,
        error: error,
        isOutcomeUnknown: true,
      );
    } catch (error) {
      state = TransactionMutationState(draft: draft, error: error);
    }
    return false;
  }

  Future<TransactionMutationResult?> _mutate(
    Future<TransactionMutationResult> Function() action,
  ) async {
    if (state.isSubmitting) return null;
    final draft = state.draft;
    state = TransactionMutationState(draft: draft, isSubmitting: true);
    try {
      final result = await action();
      state = TransactionMutationState(draft: draft, result: result);
      _invalidate(result.transaction);
      return result;
    } on ValidationApiException catch (error) {
      state = TransactionMutationState(
        draft: draft,
        error: error,
        validationErrors: error.errors,
      );
    } on NetworkApiException catch (error) {
      state = TransactionMutationState(
        draft: draft,
        error: error,
        isOutcomeUnknown: true,
      );
    } catch (error) {
      state = TransactionMutationState(draft: draft, error: error);
    }
    return null;
  }

  void _invalidate(Transaction value) {
    ref.read(homeRefreshSignalProvider.notifier).changed();
    ref.invalidate(transactionDetailProvider(value.id));
    ref.invalidate(transactionLookupsProvider);
    ref.read(accountsControllerProvider.notifier).load();
    ref.invalidate(accountDetailProvider(value.accountId));
    if (value.destinationAccountId != null) {
      ref.invalidate(accountDetailProvider(value.destinationAccountId!));
    }
    ref.read(transactionsControllerProvider.notifier).load();
    if (value.recurringOccurrenceId != null) {
      ref.invalidate(recurringOccurrenceProvider(value.recurringOccurrenceId!));
      ref.read(recurringOccurrencesProvider.notifier).load();
      ref.read(recurringSchedulesProvider.notifier).load();
      ref.invalidate(recurringForecastProvider);
      ref.invalidate(recurringReportProvider);
    }
    if (value.type != TransactionType.transfer) {
      ref
          .read(reportRefreshSignalProvider.notifier)
          .transaction(expense: value.type == TransactionType.expense);
    }
    if (value.type == TransactionType.expense) {
      final knownBudgets = ref.read(budgetsControllerProvider).items;
      for (final budget in knownBudgets) {
        ref.invalidate(budgetDetailProvider(budget.id));
        ref.invalidate(budgetSummaryProvider(budget.id));
      }
      ref.read(budgetsControllerProvider.notifier).load();
    }
  }
}
