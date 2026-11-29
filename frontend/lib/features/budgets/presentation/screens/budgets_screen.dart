import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/budget.dart';
import '../providers/budgets_controller.dart';
import '../widgets/budget_widgets.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});
  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  final _scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(budgetsControllerProvider.notifier).load());
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 240) {
        ref.read(budgetsControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(budgetsControllerProvider);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-budget'),
        onPressed: () => context.push('/budgets/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add Budget'),
      ),
      body: Column(
        children: [
          AccountsHeader(
            title: 'Budgets',
            onBack: () =>
                context.canPop() ? context.pop() : context.go('/analytics'),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(budgetsControllerProvider.notifier).load(),
                child: CustomScrollView(
                  key: const PageStorageKey('budgets-scroll'),
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(23, 27, 23, 110),
                      sliver: SliverList.list(
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final entry in const [
                                ('All', null),
                                ('Active', BudgetStatus.active),
                                ('Inactive', BudgetStatus.inactive),
                              ])
                                ChoiceChip(
                                  label: Text(entry.$1),
                                  selected: state.filter == entry.$2,
                                  onSelected: (_) => ref
                                      .read(budgetsControllerProvider.notifier)
                                      .changeFilter(entry.$2),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          if (state.status == BudgetsLoadStatus.loading)
                            for (var i = 0; i < 3; i++) ...[
                              Container(
                                height: 170,
                                decoration: BoxDecoration(
                                  color: FinMateColors.lighterBlue,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              const SizedBox(height: 13),
                            ]
                          else if (state.status == BudgetsLoadStatus.empty)
                            const BudgetStatePanel(
                              title: 'No Budgets Here',
                              message: 'Create a budget to set a spending limit for a custom period.',
                            )
                          else if (state.status == BudgetsLoadStatus.error)
                            BudgetStatePanel(
                              title: 'Unable to Load Budgets',
                              message: 'Check your connection and try again.',
                              onRetry: () => ref
                                  .read(budgetsControllerProvider.notifier)
                                  .load(),
                            )
                          else
                            for (final budget in state.items) ...[
                              BudgetCard(
                                budget: budget,
                                onTap: () =>
                                    context.push('/budgets/${budget.id}'),
                              ),
                              const SizedBox(height: 13),
                            ],
                          if (state.isLoadingMore)
                            const Padding(
                              padding: EdgeInsets.all(18),
                              child: Center(child: CircularProgressIndicator()),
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
}
