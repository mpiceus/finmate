import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../../recurring/presentation/screens/recurring_overview_screen.dart';
import '../../data/models/transaction.dart';
import '../../data/models/transaction_filter.dart';
import '../providers/transactions_controller.dart';
import '../widgets/transaction_widgets.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});
  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _scrollController = ScrollController();
  bool _recurring = false;
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(transactionsControllerProvider.notifier).load(),
    );
    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 240) {
        ref.read(transactionsControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionsControllerProvider);
    final lookups = ref.watch(transactionLookupsProvider).asData?.value;
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      floatingActionButton: _recurring
          ? null
          : FloatingActionButton.extended(
              key: const Key('add-transaction'),
              onPressed: () => context.push('/transactions/new'),
              icon: const Icon(Icons.add),
              label: const Text('Add Transaction'),
            ),
      body: Column(
        children: [
          const AccountsHeader(title: 'Transactions', showNotification: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(23, 0, 23, 12),
            child: SegmentedButton<bool>(
              key: const Key('transactions-recurring-segment'),
              segments: const [
                ButtonSegment(value: false, label: Text('Transactions')),
                ButtonSegment(value: true, label: Text('Recurring')),
              ],
              selected: {_recurring},
              showSelectedIcon: false,
              onSelectionChanged: (value) =>
                  setState(() => _recurring = value.first),
            ),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: _recurring
                  ? const RecurringOverview()
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(transactionsControllerProvider.notifier)
                          .load(),
                      child: CustomScrollView(
                        key: const PageStorageKey('transactions-scroll'),
                        controller: _scrollController,
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(23, 28, 23, 110),
                            sliver: SliverList.list(
                              children: [
                                _TypeFilter(filter: state.filter),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton.icon(
                                    key: const Key('transaction-more-filters'),
                                    onPressed: () => _showFilters(
                                      context,
                                      state.filter,
                                      lookups,
                                    ),
                                    icon: const Icon(Icons.tune, size: 18),
                                    label: const Text('Filters'),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (state.status ==
                                    TransactionsLoadStatus.loading)
                                  for (var i = 0; i < 4; i++) ...[
                                    const _Skeleton(),
                                    const SizedBox(height: 12),
                                  ]
                                else if (state.status ==
                                    TransactionsLoadStatus.error)
                                  TransactionStatePanel(
                                    title: 'Couldn’t Load Transactions',
                                    message:
                                        'Check your connection and try again.',
                                    onRetry: () => ref
                                        .read(
                                          transactionsControllerProvider
                                              .notifier,
                                        )
                                        .load(),
                                  )
                                else if (state.status ==
                                    TransactionsLoadStatus.empty)
                                  TransactionStatePanel(
                                    title: 'No Transactions Yet',
                                    message: 'Your income, expenses and transfers will appear here.',
                                  )
                                else
                                  for (final item in state.items) ...[
                                    TransactionCard(
                                      transaction: item,
                                      accountLabel:
                                          lookups?.accountName(
                                            item.accountId,
                                          ) ??
                                          'Account #${item.accountId}',
                                      categoryLabel: item.categoryId == null
                                          ? null
                                          : lookups?.categoryName(
                                                  item.categoryId!,
                                                ) ??
                                                'Category #${item.categoryId}',
                                      category: item.categoryId == null
                                          ? null
                                          : lookups?.categories[item
                                                .categoryId],
                                      onTap: () => context.push(
                                        '/transactions/${item.id}',
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                if (state.isLoadingMore)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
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

  Future<void> _showFilters(
    BuildContext context,
    TransactionFilter initial,
    TransactionLookups? lookups,
  ) async {
    var status = initial.status;
    var sort = initial.sort;
    var direction = initial.direction;
    var accountId = initial.accountId;
    var categoryId = initial.categoryId;
    var dateFrom = initial.dateFrom;
    var dateTo = initial.dateTo;
    final result = await showModalBottomSheet<TransactionFilter>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Transaction Filters',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _FilterFieldLabel(
                  label: 'Status',
                  child: DropdownButtonFormField<TransactionStatus?>(
                    initialValue: status,
                    decoration: const InputDecoration(),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All statuses'),
                      ),
                      DropdownMenuItem(
                        value: TransactionStatus.completed,
                        child: Text('Completed'),
                      ),
                      DropdownMenuItem(
                        value: TransactionStatus.cancelled,
                        child: Text('Cancelled'),
                      ),
                    ],
                    onChanged: (v) => setModalState(() => status = v),
                  ),
                ),
                const SizedBox(height: 12),
                _FilterFieldLabel(
                  label: 'Account',
                  child: DropdownButtonFormField<int?>(
                    initialValue:
                        lookups?.accounts.containsKey(accountId) == true
                        ? accountId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All accounts'),
                      ),
                      ...?lookups?.accounts.values.map(
                        (item) => DropdownMenuItem<int?>(
                          value: item.id,
                          child: Text(
                            item.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        setModalState(() => accountId = value),
                  ),
                ),
                const SizedBox(height: 12),
                _FilterFieldLabel(
                  label: 'Category',
                  child: DropdownButtonFormField<int?>(
                    initialValue:
                        lookups?.categories.containsKey(categoryId) == true
                        ? categoryId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All categories'),
                      ),
                      ...?lookups?.categories.values.map(
                        (item) => DropdownMenuItem<int?>(
                          value: item.id,
                          child: Text(
                            item.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        setModalState(() => categoryId = value),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final value = await showDatePicker(
                            context: context,
                            initialDate: dateFrom ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (value != null) {
                            setModalState(() => dateFrom = value);
                          }
                        },
                        child: Text(
                          dateFrom == null
                              ? 'From date'
                              : FinMateFormatters.date(dateFrom!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final value = await showDatePicker(
                            context: context,
                            initialDate: dateTo ?? dateFrom ?? DateTime.now(),
                            firstDate: dateFrom ?? DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (value != null) {
                            setModalState(() => dateTo = value);
                          }
                        },
                        child: Text(
                          dateTo == null
                              ? 'To date'
                              : FinMateFormatters.date(dateTo!),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _FilterFieldLabel(
                  label: 'Sort by',
                  child: DropdownButtonFormField<String>(
                    initialValue: sort,
                    decoration: const InputDecoration(),
                    items: const [
                      DropdownMenuItem(
                        value: 'transaction_date',
                        child: Text('Date'),
                      ),
                      DropdownMenuItem(value: 'amount', child: Text('Amount')),
                      DropdownMenuItem(
                        value: 'transaction_id',
                        child: Text('Transaction ID'),
                      ),
                    ],
                    onChanged: (v) => setModalState(() => sort = v!),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Oldest first'),
                  value: direction == 'asc',
                  onChanged: (v) =>
                      setModalState(() => direction = v ? 'asc' : 'desc'),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    initial.copyWith(
                      status: status,
                      clearStatus: status == null,
                      accountId: accountId,
                      clearAccount: accountId == null,
                      categoryId: categoryId,
                      clearCategory: categoryId == null,
                      dateFrom: dateFrom,
                      clearDateFrom: dateFrom == null,
                      dateTo: dateTo,
                      clearDateTo: dateTo == null,
                      sort: sort,
                      direction: direction,
                    ),
                  ),
                  child: const Text('Apply Filters'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != null) {
      await ref
          .read(transactionsControllerProvider.notifier)
          .changeFilter(result);
    }
  }
}

class _FilterFieldLabel extends StatelessWidget {
  const _FilterFieldLabel({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 6),
      child,
    ],
  );
}

class _TypeFilter extends ConsumerWidget {
  const _TypeFilter({required this.filter});
  final TransactionFilter filter;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: 8,
    children: [
      ChoiceChip(
        label: const Text('All'),
        selected: filter.type == null,
        onSelected: (_) => ref
            .read(transactionsControllerProvider.notifier)
            .changeFilter(filter.copyWith(clearType: true)),
      ),
      for (final type in TransactionType.values)
        ChoiceChip(
          label: Text(type.name[0].toUpperCase() + type.name.substring(1)),
          selected: filter.type == type,
          onSelected: (_) => ref
              .read(transactionsControllerProvider.notifier)
              .changeFilter(filter.copyWith(type: type)),
        ),
    ],
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) => Container(
    height: 82,
    decoration: BoxDecoration(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(22),
    ),
  );
}
