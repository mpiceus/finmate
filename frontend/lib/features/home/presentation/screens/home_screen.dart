import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../budgets/presentation/widgets/budget_widgets.dart';
import '../../../profile/presentation/providers/profile_controller.dart';
import '../../../transactions/presentation/providers/transactions_controller.dart';
import '../../../transactions/presentation/widgets/transaction_widgets.dart';
import '../providers/home_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeControllerProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(homeRefreshSignalProvider, (_, _) {
      ref.read(homeControllerProvider.notifier).load(refresh: true);
    });
    final state = ref.watch(homeControllerProvider);
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(23, 16, 23, 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome back,',
                          style: TextStyle(fontSize: 13),
                        ),
                        Text(
                          user.asData?.value.fullName ?? 'FinMate user',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    key: const Key('home-profile-link'),
                    onTap: () => context.go('/profile'),
                    borderRadius: BorderRadius.circular(30),
                    child: CircleAvatar(
                      radius: 25,
                      backgroundColor: FinMateColors.lighterBlue,
                      child: Text(user.asData?.value.initials ?? '?'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: RefreshIndicator(
                onRefresh: () => ref
                    .read(homeControllerProvider.notifier)
                    .load(refresh: true),
                child: ListView(
                  key: const Key('home-dashboard-scroll'),
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 100),
                  children: [
                    _FinancialOverview(state: state),
                    const SizedBox(height: 18),
                    const _SectionTitle('Quick Actions'),
                    const SizedBox(height: 10),
                    const _QuickActions(),
                    const SizedBox(height: 22),
                    _BudgetSection(state: state),
                    const SizedBox(height: 22),
                    _GoalsSection(state: state),
                    const SizedBox(height: 22),
                    _UpcomingSection(state: state),
                    const SizedBox(height: 22),
                    _RecentSection(state: state),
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

class _FinancialOverview extends StatelessWidget {
  const _FinancialOverview({required this.state});
  final HomeState state;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _AsyncPanel(
        value: state.overview,
        errorLabel: 'Balance unavailable',
        builder: (value) => Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: FinMateColors.oceanBlue,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOTAL BALANCE',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 5),
              Text(
                FinMateFormatters.money(value.totalCurrentBalance),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Available ${FinMateFormatters.money(value.totalAvailableBalance)}  •  Reserved ${FinMateFormatters.money(value.totalReservedBalance)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _AsyncPanel(
        value: state.cashFlow,
        errorLabel: 'Monthly cash flow unavailable',
        builder: (value) => Row(
          children: [
            Expanded(
              child: _MetricCard(
                'Income this month',
                value.totalIncome,
                const Color(0xFF087F65),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                'Expense this month',
                value.totalExpense,
                FinMateColors.oceanBlue,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.label, this.value, this.color);
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 5),
        Text(
          FinMateFormatters.money(value),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _BudgetSection extends StatelessWidget {
  const _BudgetSection({required this.state});
  final HomeState state;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(
        'Current Budget',
        action: 'View Budgets',
        onTap: () => context.push('/budgets'),
      ),
      const SizedBox(height: 10),
      _AsyncPanel(
        value: state.budget,
        errorLabel: 'Budget unavailable',
        builder: (budget) {
          if (budget == null) {
            return const _EmptyCard('No active budget covers today.');
          }
          final summary = budget.summary;
          return InkWell(
            onTap: () => context.push('/budgets/${budget.id}'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FinMateColors.lighterBlue,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    budget.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  if (summary != null)
                    BudgetAllocationBar(summary: summary)
                  else
                    const Text('Summary is not available.'),
                ],
              ),
            ),
          );
        },
      ),
    ],
  );
}

class _GoalsSection extends StatelessWidget {
  const _GoalsSection({required this.state});
  final HomeState state;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(
        'Saving Goals',
        action: 'See All',
        onTap: () => context.push('/goals'),
      ),
      const SizedBox(height: 10),
      _AsyncPanel(
        value: state.goals,
        errorLabel: 'Saving goals unavailable',
        builder: (report) {
          final goals = report.goals
              .where((g) => g.status == 'IN_PROGRESS')
              .take(2)
              .toList();
          if (goals.isEmpty) return const _EmptyCard('No active saving goals.');
          return Column(
            children: [
              for (final goal in goals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    tileColor: FinMateColors.lighterBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onTap: () => context.push('/goals/${goal.id}'),
                    title: Text(goal.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${FinMateFormatters.money(goal.savedAmount)} of ${FinMateFormatters.money(goal.targetAmount)}',
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value:
                              (double.tryParse(goal.progressPercentage) ?? 0)
                                  .clamp(0, 100) /
                              100,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _UpcomingSection extends StatelessWidget {
  const _UpcomingSection({required this.state});
  final HomeState state;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(
        'Upcoming Transactions',
        action: 'Recurring',
        onTap: () => context.go('/transactions'),
      ),
      const SizedBox(height: 10),
      _AsyncPanel(
        value: state.upcoming,
        errorLabel: 'Upcoming items unavailable',
        builder: (items) => items.isEmpty
            ? const _EmptyCard('No materialized upcoming occurrences.')
            : Column(
                children: [
                  for (final item in items)
                    Card(
                      child: ListTile(
                        onTap: item.occurrenceId == null
                            ? null
                            : () => context.push(
                                '/recurring/occurrences/${item.occurrenceId}',
                              ),
                        leading: const Icon(Icons.event_repeat),
                        title: Text(item.name),
                        subtitle: Text(
                          '${FinMateFormatters.date(item.date)} • ${item.label}',
                        ),
                        trailing: Text(FinMateFormatters.money(item.amount)),
                      ),
                    ),
                ],
              ),
      ),
    ],
  );
}

class _RecentSection extends ConsumerWidget {
  const _RecentSection({required this.state});
  final HomeState state;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookups = ref.watch(transactionLookupsProvider).asData?.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          'Recent Transactions',
          action: 'See All',
          onTap: () => context.go('/transactions'),
        ),
        const SizedBox(height: 10),
        _AsyncPanel(
          value: state.transactions,
          errorLabel: 'Recent transactions unavailable',
          builder: (items) => items.isEmpty
              ? const _EmptyCard('No completed transactions yet.')
              : Column(
                  children: [
                    for (final item in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TransactionCard(
                          transaction: item,
                          accountLabel:
                              lookups?.accountName(item.accountId) ??
                              'Account #${item.accountId}',
                          categoryLabel: item.categoryId == null
                              ? null
                              : lookups?.categoryName(item.categoryId!),
                          onTap: () => context.push('/transactions/${item.id}'),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 9,
    runSpacing: 9,
    children: [
      _Quick(
        Icons.add_card,
        'Add Transaction',
        () => context.push('/transactions/new'),
      ),
      _Quick(
        Icons.account_balance_wallet,
        'Accounts',
        () => context.push('/accounts'),
      ),
      _Quick(Icons.pie_chart, 'Budgets', () => context.push('/budgets')),
      _Quick(Icons.savings, 'Saving Goals', () => context.push('/goals')),
    ],
  );
}

class _Quick extends StatelessWidget {
  const _Quick(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: Icon(icon, size: 18),
    label: Text(label),
    onPressed: onTap,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
    ],
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(message, textAlign: TextAlign.center),
  );
}

class _AsyncPanel<T> extends ConsumerWidget {
  const _AsyncPanel({
    required this.value,
    required this.errorLabel,
    required this.builder,
  });
  final AsyncValue<T> value;
  final String errorLabel;
  final Widget Function(T) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => value.when(
    loading: () => const Padding(
      padding: EdgeInsets.all(18),
      child: Center(child: CircularProgressIndicator()),
    ),
    error: (_, _) => _EmptyCard(errorLabel),
    data: builder,
  );
}
