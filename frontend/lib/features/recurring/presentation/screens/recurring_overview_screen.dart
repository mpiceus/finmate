import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../providers/recurring_controller.dart';

class RecurringOverview extends ConsumerWidget {
  const RecurringOverview({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(recurringReportProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(recurringReportProvider);
        ref.invalidate(recurringForecastProvider);
        await ref.read(recurringReportProvider.future);
      },
      child: ListView(
        key: const PageStorageKey('recurring-overview-scroll'),
        padding: const EdgeInsets.fromLTRB(23, 22, 23, 120),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recurring Overview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              FilledButton.icon(
                key: const Key('create-schedule'),
                onPressed: () => context.push('/recurring/schedules/new'),
                icon: const Icon(Icons.add),
                label: const Text('Create'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          report.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => _Panel(
              title: 'Overview unavailable',
              subtitle: 'Schedules and occurrences remain accessible.',
              icon: Icons.cloud_off,
              onTap: () => ref.invalidate(recurringReportProvider),
            ),
            data: (value) => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _Count(label: 'Upcoming', value: value.upcomingCount),
                _Count(label: 'Due', value: value.dueCount),
                _Count(
                  label: 'Overdue',
                  value: value.overdueCount,
                  warning: value.overdueCount > 0,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Panel(
            title: 'Recurring Schedules',
            subtitle: 'Create, review, pause or resume schedules.',
            icon: Icons.event_repeat,
            onTap: () => context.push('/recurring/schedules'),
          ),
          const SizedBox(height: 12),
          _Panel(
            title: 'Pending Occurrences',
            subtitle: 'Review due, upcoming and overdue occurrences.',
            icon: Icons.pending_actions,
            onTap: () => context.push('/recurring/occurrences'),
          ),
          const SizedBox(height: 12),
          _Panel(
            title: '30-day Forecast',
            subtitle: 'Projected events, balances and deficit warnings.',
            icon: Icons.insights,
            onTap: () => context.push('/recurring/forecast'),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.label,
    required this.value,
    this.warning = false,
  });
  final String label;
  final int value;
  final bool warning;
  @override
  Widget build(BuildContext context) => Container(
    width: 100,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: warning ? const Color(0xFFFFE0B2) : FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Text('$value', style: Theme.of(context).textTheme.titleLarge),
        Text(label),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: FinMateColors.lighterBlue,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );
}
