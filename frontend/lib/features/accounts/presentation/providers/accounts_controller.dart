import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../home/presentation/providers/home_controller.dart';
import '../../data/accounts_repository.dart';
import '../../data/models/account.dart';
import '../../data/models/account_page.dart';
import '../../data/models/account_summary.dart';

enum AccountsLoadStatus { initial, loading, success, empty, error }

class AccountsState {
  const AccountsState({
    this.filter = AccountsFilter.active,
    this.status = AccountsLoadStatus.initial,
    this.accounts = const [],
    this.pagination,
    this.error,
    this.isLoadingMore = false,
    this.summary,
    this.isSummaryLoading = false,
    this.summaryError,
  });

  final AccountsFilter filter;
  final AccountsLoadStatus status;
  final List<Account> accounts;
  final AccountPagination? pagination;
  final Object? error;
  final bool isLoadingMore;
  final AccountSummary? summary;
  final bool isSummaryLoading;
  final Object? summaryError;

  bool get canLoadMore => pagination?.hasMore == true && !isLoadingMore;

  AccountsState copyWith({
    AccountsFilter? filter,
    AccountsLoadStatus? status,
    List<Account>? accounts,
    AccountPagination? pagination,
    bool clearPagination = false,
    Object? error,
    bool clearError = false,
    bool? isLoadingMore,
    AccountSummary? summary,
    bool? isSummaryLoading,
    Object? summaryError,
    bool clearSummaryError = false,
  }) => AccountsState(
    filter: filter ?? this.filter,
    status: status ?? this.status,
    accounts: accounts ?? this.accounts,
    pagination: clearPagination ? null : pagination ?? this.pagination,
    error: clearError ? null : error ?? this.error,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    summary: summary ?? this.summary,
    isSummaryLoading: isSummaryLoading ?? this.isSummaryLoading,
    summaryError: clearSummaryError ? null : summaryError ?? this.summaryError,
  );
}

final accountsControllerProvider =
    NotifierProvider<AccountsController, AccountsState>(AccountsController.new);

class AccountsController extends Notifier<AccountsState> {
  int _requestGeneration = 0;

  AccountsRepository get _repository => ref.read(accountsRepositoryProvider);

  @override
  AccountsState build() => const AccountsState();

  Future<void> load({bool refreshSummary = true}) async {
    final generation = ++_requestGeneration;
    state = state.copyWith(
      status: AccountsLoadStatus.loading,
      accounts: const [],
      clearPagination: true,
      clearError: true,
    );
    final listFuture = _repository.getAccounts(filter: state.filter, page: 1);
    if (refreshSummary) unawaitedSummary(generation);
    try {
      final page = await listFuture;
      if (generation != _requestGeneration) return;
      state = state.copyWith(
        status: page.accounts.isEmpty
            ? AccountsLoadStatus.empty
            : AccountsLoadStatus.success,
        accounts: page.accounts,
        pagination: page.pagination,
        clearError: true,
      );
    } catch (error) {
      if (generation != _requestGeneration) return;
      state = state.copyWith(status: AccountsLoadStatus.error, error: error);
    }
  }

  Future<void> unawaitedSummary(int generation) async {
    state = state.copyWith(isSummaryLoading: true, clearSummaryError: true);
    try {
      final summary = await _repository.getSummary();
      if (generation != _requestGeneration) return;
      state = state.copyWith(
        summary: summary,
        isSummaryLoading: false,
        clearSummaryError: true,
      );
    } catch (error) {
      if (generation != _requestGeneration) return;
      state = state.copyWith(isSummaryLoading: false, summaryError: error);
    }
  }

  Future<void> changeFilter(AccountsFilter filter) async {
    if (filter == state.filter) return;
    _requestGeneration++;
    state = state.copyWith(filter: filter);
    await load(refreshSummary: false);
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final generation = _requestGeneration;
    final nextPage = state.pagination!.currentPage + 1;
    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await _repository.getAccounts(
        filter: state.filter,
        page: nextPage,
      );
      if (generation != _requestGeneration) return;
      final byId = <int, Account>{
        for (final account in state.accounts) account.id: account,
      };
      for (final account in page.accounts) {
        byId[account.id] = account;
      }
      state = state.copyWith(
        accounts: byId.values.toList(growable: false),
        pagination: page.pagination,
        isLoadingMore: false,
      );
    } catch (error) {
      if (generation != _requestGeneration) return;
      state = state.copyWith(isLoadingMore: false, error: error);
    }
  }

  Future<void> refreshAfterMutation() => load();
}

final accountDetailProvider = FutureProvider.family<Account, int>(
  (ref, id) => ref.watch(accountsRepositoryProvider).getAccount(id),
  retry: (_, _) => null,
);

/// A single paginated account metadata lookup shared by cross-feature pickers.
/// Reservation balances remain sourced from the Saving Goals endpoint.
final accountLookupProvider = FutureProvider<Map<int, Account>>((ref) async {
  final repository = ref.watch(accountsRepositoryProvider);
  final result = <int, Account>{};
  var page = 1;
  while (true) {
    final response = await repository.getAccounts(
      filter: AccountsFilter.all,
      page: page,
      perPage: 100,
    );
    for (final account in response.accounts) {
      result[account.id] = account;
    }
    if (!response.pagination.hasMore) break;
    page++;
  }
  return result;
});

class AccountDraft {
  const AccountDraft({
    this.name = '',
    this.type = AccountType.regular,
    this.bankName = '',
    this.bankAccountNumber = '',
    this.initialBalance = '0',
  });

  factory AccountDraft.fromAccount(Account account) => AccountDraft(
    name: account.name,
    type: account.type,
    bankName: account.bankName ?? '',
    bankAccountNumber: account.bankAccountNumber ?? '',
    initialBalance: account.initialBalance,
  );

  final String name;
  final AccountType type;
  final String bankName;
  final String bankAccountNumber;
  final String initialBalance;

  AccountDraft copyWith({
    String? name,
    AccountType? type,
    String? bankName,
    String? bankAccountNumber,
    String? initialBalance,
  }) => AccountDraft(
    name: name ?? this.name,
    type: type ?? this.type,
    bankName: bankName ?? this.bankName,
    bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
    initialBalance: initialBalance ?? this.initialBalance,
  );

  Map<String, dynamic> createPayload() => {
    'account_name': name.trim(),
    'account_type': type.wireValue,
    'bank_name': bankName.trim(),
    'bank_account_number': bankAccountNumber.trim(),
    'initial_balance': initialBalance.trim(),
  };

  Map<String, dynamic> changedPayload(Account original) {
    final payload = <String, dynamic>{};
    if (name.trim() != original.name) payload['account_name'] = name.trim();
    if (bankName.trim() != (original.bankName ?? '')) {
      payload['bank_name'] = bankName.trim();
    }
    if (bankAccountNumber.trim() != (original.bankAccountNumber ?? '')) {
      payload['bank_account_number'] = bankAccountNumber.trim();
    }
    if (initialBalance.trim() != original.initialBalance) {
      payload['initial_balance'] = initialBalance.trim();
    }
    return payload;
  }
}

class AccountMutationState {
  const AccountMutationState({
    this.draft = const AccountDraft(),
    this.isSubmitting = false,
    this.error,
    this.validationErrors = const {},
    this.isOutcomeUnknown = false,
    this.result,
  });

  final AccountDraft draft;
  final bool isSubmitting;
  final Object? error;
  final Map<String, List<String>> validationErrors;
  final bool isOutcomeUnknown;
  final Account? result;
}

final accountMutationProvider =
    NotifierProvider<AccountMutationController, AccountMutationState>(
      AccountMutationController.new,
    );

class AccountMutationController extends Notifier<AccountMutationState> {
  AccountsRepository get _repository => ref.read(accountsRepositoryProvider);

  @override
  AccountMutationState build() => const AccountMutationState();

  void startCreate() => state = const AccountMutationState();

  void startEdit(Account account) =>
      state = AccountMutationState(draft: AccountDraft.fromAccount(account));

  void updateDraft(AccountDraft draft) => state = AccountMutationState(
    draft: draft,
    validationErrors: state.validationErrors,
  );

  Future<Account?> create() =>
      _mutate(() => _repository.createAccount(state.draft.createPayload()));

  Future<Account?> edit(Account original) {
    final payload = state.draft.changedPayload(original);
    if (payload.isEmpty) return Future.value(original);
    return _mutate(() => _repository.updateAccount(original.id, payload));
  }

  Future<Account?> setStatus(Account account, AccountStatus status) {
    if (account.isCash && status == AccountStatus.inactive) {
      state = AccountMutationState(
        draft: state.draft,
        error: const ConflictApiException(
          'Cash account cannot be deactivated.',
        ),
      );
      return Future.value();
    }
    return _mutate(
      () => _repository.updateAccount(account.id, {'status': status.wireValue}),
    );
  }

  Future<Account?> _mutate(Future<Account> Function() action) async {
    final retainedDraft = state.draft;
    state = AccountMutationState(draft: retainedDraft, isSubmitting: true);
    try {
      final account = await action();
      state = AccountMutationState(draft: retainedDraft, result: account);
      ref.invalidate(accountDetailProvider(account.id));
      await ref
          .read(accountsControllerProvider.notifier)
          .refreshAfterMutation();
      ref.read(homeRefreshSignalProvider.notifier).changed();
      return account;
    } on ValidationApiException catch (error) {
      state = AccountMutationState(
        draft: retainedDraft,
        error: error,
        validationErrors: error.errors,
      );
    } on NetworkApiException catch (error) {
      state = AccountMutationState(
        draft: retainedDraft,
        error: error,
        isOutcomeUnknown: true,
      );
    } catch (error) {
      state = AccountMutationState(draft: retainedDraft, error: error);
    }
    return null;
  }
}
