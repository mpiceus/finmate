import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/saving_goal.dart';
import '../providers/saving_goals_controller.dart';
import '../widgets/saving_goal_widgets.dart';

class SavingGoalsScreen extends ConsumerStatefulWidget {
  const SavingGoalsScreen({super.key});
  @override
  ConsumerState<SavingGoalsScreen> createState() => _SavingGoalsScreenState();
}

class _SavingGoalsScreenState extends ConsumerState<SavingGoalsScreen> {
  final _scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(savingGoalsControllerProvider.notifier).load(),
    );
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 240) {
        ref.read(savingGoalsControllerProvider.notifier).loadMore();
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
    final state = ref.watch(savingGoalsControllerProvider);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: 'Saving Goals',
            showNotification: false,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          key: const Key('new-goal-action'),
                          onPressed: () => context.push('/goals/new'),
                          icon: const Icon(Icons.add),
                          label: const Text('New Saving Goal'),
                        ),
                        const SizedBox(height: 14),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _chip('All', null, state.filter),
                              _chip(
                                'In Progress',
                                SavingGoalStatus.inProgress,
                                state.filter,
                              ),
                              _chip(
                                'Completed',
                                SavingGoalStatus.completed,
                                state.filter,
                              ),
                              _chip(
                                'Cancelled',
                                SavingGoalStatus.cancelled,
                                state.filter,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _body(state)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    String label,
    SavingGoalStatus? value,
    SavingGoalStatus? selected,
  ) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: value == selected,
      onSelected: (_) =>
          ref.read(savingGoalsControllerProvider.notifier).changeFilter(value),
    ),
  );
  Widget _body(SavingGoalsState state) {
    switch (state.status) {
      case SavingGoalsLoadStatus.initial:
      case SavingGoalsLoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case SavingGoalsLoadStatus.empty:
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(savingGoalsControllerProvider.notifier).load(),
          child: ListView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 120),
            children: const [
              SizedBox(height: 120),
              GoalStatePanel(
                title: 'No saving goals yet',
                message: 'Create a goal to start planning your savings.',
              ),
            ],
          ),
        );
      case SavingGoalsLoadStatus.error:
        return GoalStatePanel(
          title: 'Unable to load goals',
          message: 'Check your connection and try again.',
          onRetry: () =>
              ref.read(savingGoalsControllerProvider.notifier).load(),
        );
      case SavingGoalsLoadStatus.success:
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(savingGoalsControllerProvider.notifier).load(),
          child: ListView.separated(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 120),
            itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 13),
            itemBuilder: (context, index) {
              if (index == state.items.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              final goal = state.items[index];
              return SavingGoalCard(
                goal: goal,
                onTap: () => context.push('/goals/${goal.id}'),
              );
            },
          ),
        );
    }
  }
}
