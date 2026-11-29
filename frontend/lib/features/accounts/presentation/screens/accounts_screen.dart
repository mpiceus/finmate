import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../data/accounts_repository.dart';
import '../providers/accounts_controller.dart';
import '../widgets/account_widgets.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});
  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(accountsControllerProvider.notifier).load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountsControllerProvider);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          const AccountsHeader(title: 'Accounts', showNotification: true),
          Expanded(
            child: FinMateContentSurface(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(accountsControllerProvider.notifier).load(),
                child: CustomScrollView(
                  key: const Key('accounts-list'),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(23, 32, 23, 24),
                      sliver: SliverList.list(
                        children: state.status == AccountsLoadStatus.error
                            ? [
                                _AccountsErrorPanel(
                                  message: _message(state.error),
                                  onRetry: () => ref
                                      .read(accountsControllerProvider.notifier)
                                      .load(),
                                ),
                              ]
                            : [
                                _Summary(state: state),
                                const SizedBox(height: 14),
                                const Text(
                                  'Your Accounts',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                AccountsFilterBar(
                                  value: state.filter,
                                  onChanged: (value) => ref
                                      .read(accountsControllerProvider.notifier)
                                      .changeFilter(value),
                                ),
                                const SizedBox(height: 10),
                                _Body(state: state),
                                if (state.status ==
                                    AccountsLoadStatus.success) ...[
                                  const SizedBox(height: 14),
                                  Center(
                                    child: FinMateActionButton(
                                      label: '+ Add Account',
                                      onPressed: () =>
                                          context.push('/accounts/new'),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 24),
                              ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.state});
  final AccountsState state;
  @override
  Widget build(BuildContext context) {
    if (state.summary != null) {
      return AccountSummaryCard(summary: state.summary!);
    }
    if (state.isSummaryLoading) {
      return Container(
        height: 104,
        decoration: BoxDecoration(
          color: FinMateColors.lighterBlue,
          borderRadius: BorderRadius.circular(22),
        ),
      );
    }
    if (state.summaryError != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: FinMateColors.lighterBlue,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Text(
          'Balance summary is unavailable. Pull to retry.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});
  final AccountsState state;
  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (state.status) {
    AccountsLoadStatus.initial ||
    AccountsLoadStatus.loading => const AccountsSkeleton(),
    AccountsLoadStatus.empty => AccountsMessage(
      title: state.filter == AccountsFilter.inactive
          ? 'No inactive accounts'
          : 'No accounts found',
      message: state.filter == AccountsFilter.active
          ? 'Your cash account will appear here after registration.'
          : 'Try another status filter.',
      actionLabel: state.filter == AccountsFilter.active
          ? '+ Add Account'
          : 'Show Active',
      onAction: state.filter == AccountsFilter.active
          ? () => context.push('/accounts/new')
          : () => ref
                .read(accountsControllerProvider.notifier)
                .changeFilter(AccountsFilter.active),
    ),
    AccountsLoadStatus.error => const SizedBox.shrink(),
    AccountsLoadStatus.success => Column(
      children: [
        for (final account in state.accounts) ...[
          AccountCard(
            account: account,
            onTap: () => context.push('/accounts/${account.id}'),
          ),
          const SizedBox(height: 14),
        ],
        if (state.pagination?.hasMore == true)
          FinMateActionButton(
            key: const Key('load-more-accounts'),
            label: 'Load More',
            loading: state.isLoadingMore,
            onPressed: () =>
                ref.read(accountsControllerProvider.notifier).loadMore(),
          ),
      ],
    ),
  };
}

class _AccountsErrorPanel extends StatelessWidget {
  const _AccountsErrorPanel({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 17),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE8E8),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Couldn’t Load Accounts',
              style: TextStyle(
                color: Color(0xFFFF2020),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(message, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
      const SizedBox(height: 14),
      FinMateActionButton(label: 'Try Again', onPressed: onRetry),
    ],
  );
}

String _message(Object? error) => switch (error) {
  UnauthorizedApiException() =>
    'Your session has expired. Please sign in again.',
  NetworkApiException() =>
    'Check your connection and try again. Your data has not been changed.',
  ServerApiException() =>
    'The server is temporarily unavailable. Please try again.',
  _ => 'Check your connection and try again. Your data has not been changed.',
};
