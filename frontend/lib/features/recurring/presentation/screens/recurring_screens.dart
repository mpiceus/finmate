import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../../transactions/presentation/widgets/transaction_widgets.dart';
import '../../data/models/recurring_models.dart';
import '../../data/recurring_repository.dart';
import '../providers/recurring_controller.dart';

class RecurringScheduleListScreen extends ConsumerStatefulWidget {
  const RecurringScheduleListScreen({super.key});
  @override
  ConsumerState<RecurringScheduleListScreen> createState() =>
      _ScheduleListState();
}

class _ScheduleListState extends ConsumerState<RecurringScheduleListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(recurringSchedulesProvider.notifier).load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recurringSchedulesProvider);
    return _Page(
      title: 'Recurring Schedules',
      child: RefreshIndicator(
        onRefresh: () => ref.read(recurringSchedulesProvider.notifier).load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(23, 22, 23, 100),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final item in const <String?>[
                  null,
                  'ACTIVE',
                  'PAUSED',
                  'COMPLETED',
                ])
                  ChoiceChip(
                    label: Text(item ?? 'All'),
                    selected: state.filter == item,
                    onSelected: (_) => ref
                        .read(recurringSchedulesProvider.notifier)
                        .load(item ?? ''),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => context.push('/recurring/schedules/new'),
                icon: const Icon(Icons.add),
                label: const Text('Create Schedule'),
              ),
            ),
            const SizedBox(height: 14),
            if (state.loading)
              const Center(child: CircularProgressIndicator())
            else if (state.error != null)
              _State(
                'Couldn’t load schedules',
                onRetry: () =>
                    ref.read(recurringSchedulesProvider.notifier).load(),
              )
            else if (state.items.isEmpty)
              const _State('No recurring schedules yet')
            else
              for (final item in state.items) _ScheduleCard(item),
            if (state.hasMore)
              TextButton(
                onPressed: () =>
                    ref.read(recurringSchedulesProvider.notifier).loadMore(),
                child: const Text('Load more'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends ConsumerWidget {
  const _ScheduleCard(this.value);
  final RecurringSchedule value;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookup = ref.watch(recurringLookupsProvider).asData?.value;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: FinMateColors.lighterBlue,
      child: ListTile(
        key: Key('schedule-${value.id}'),
        leading: Icon(
          value.type == RecurringType.expense
              ? Icons.arrow_upward
              : Icons.arrow_downward,
        ),
        title: Text(value.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${value.frequency.name.toUpperCase()} • ${lookup?.accountName(value.accountId) ?? 'Account #${value.accountId}'}\nNext: ${value.nextOccurrence == null ? '—' : FinMateFormatters.date(value.nextOccurrence!)}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(FinMateFormatters.money(value.amount)),
            Text(
              value.status.name.toUpperCase(),
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
        onTap: () => context.push('/recurring/schedules/${value.id}'),
      ),
    );
  }
}

class RecurringOccurrenceListScreen extends ConsumerStatefulWidget {
  const RecurringOccurrenceListScreen({super.key});
  @override
  ConsumerState<RecurringOccurrenceListScreen> createState() =>
      _OccurrenceListState();
}

class _OccurrenceListState
    extends ConsumerState<RecurringOccurrenceListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(recurringOccurrencesProvider.notifier).load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recurringOccurrencesProvider);
    return _Page(
      title: 'Occurrences',
      child: RefreshIndicator(
        onRefresh: () => ref.read(recurringOccurrencesProvider.notifier).load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(23, 22, 23, 100),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in const <String?>[
                    null,
                    'PENDING',
                    'UPCOMING',
                    'DUE',
                    'OVERDUE',
                    'CONFIRMED',
                    'SKIPPED',
                    'SUPPRESSED',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item ?? 'All'),
                        selected: state.filter == item,
                        onSelected: (_) => ref
                            .read(recurringOccurrencesProvider.notifier)
                            .load(item ?? ''),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (state.loading)
              const Center(child: CircularProgressIndicator())
            else if (state.error != null)
              _State(
                'Couldn’t load occurrences',
                onRetry: () =>
                    ref.read(recurringOccurrencesProvider.notifier).load(),
              )
            else if (state.items.isEmpty)
              const _State('No occurrences for this filter')
            else
              for (final item in state.items) _OccurrenceCard(item),
            if (state.hasMore)
              TextButton(
                onPressed: () =>
                    ref.read(recurringOccurrencesProvider.notifier).loadMore(),
                child: const Text('Load more'),
              ),
          ],
        ),
      ),
    );
  }
}

class _OccurrenceCard extends ConsumerWidget {
  const _OccurrenceCard(this.value);

  final RecurringOccurrence value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookup = ref.watch(recurringLookupsProvider).asData?.value;
    final account =
        lookup?.accountName(value.accountId) ?? 'Account #${value.accountId}';
    final category =
        lookup?.categoryName(value.categoryId) ??
        'Category #${value.categoryId}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        key: Key('occurrence-${value.id}'),
        title: Text(value.name),
        subtitle: Text(
          '${FinMateFormatters.date(value.date)} • ${value.displayState}\n'
          '$account • $category',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Text(FinMateFormatters.money(value.amount)),
        onTap: () => context.push('/recurring/occurrences/${value.id}'),
      ),
    );
  }
}

class RecurringScheduleDetailScreen extends ConsumerWidget {
  const RecurringScheduleDetailScreen({required this.scheduleId, super.key});
  final int scheduleId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Page(
    title: 'Schedule Details',
    child: ref
        .watch(recurringScheduleProvider(scheduleId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _State(
            'Unable to load schedule',
            onRetry: () =>
                ref.invalidate(recurringScheduleProvider(scheduleId)),
          ),
          data: (value) {
            final lookups = ref.watch(recurringLookupsProvider).asData?.value;
            return ListView(
              padding: const EdgeInsets.fromLTRB(23, 22, 23, 100),
              children: [
                _Summary(
                  title: value.name,
                  rows: {
                    'Type': value.type.name.toUpperCase(),
                    'Amount': FinMateFormatters.money(value.amount),
                    'Frequency': value.frequency.name.toUpperCase(),
                    'Account':
                        lookups?.accountName(value.accountId) ??
                        'Account #${value.accountId}',
                    'Category':
                        lookups?.categoryName(value.categoryId) ??
                        'Category #${value.categoryId}',
                    'Start date': FinMateFormatters.date(value.startDate),
                    'End date': value.endDate == null
                        ? 'No end date'
                        : FinMateFormatters.date(value.endDate!),
                    'Next occurrence': value.nextOccurrence == null
                        ? '—'
                        : FinMateFormatters.date(value.nextOccurrence!),
                    'Status': value.status.name.toUpperCase(),
                  },
                ),
                const SizedBox(height: 16),
                if (value.status != RecurringScheduleStatus.completed)
                  FilledButton(
                    onPressed: () =>
                        context.push('/recurring/schedules/${value.id}/edit'),
                    child: const Text('Edit Schedule'),
                  ),
                const SizedBox(height: 8),
                if (value.status == RecurringScheduleStatus.active)
                  OutlinedButton(
                    onPressed: () =>
                        _scheduleAction(context, ref, value, pause: true),
                    child: const Text('Pause Schedule'),
                  ),
                if (value.status == RecurringScheduleStatus.paused)
                  OutlinedButton(
                    onPressed: () =>
                        _scheduleAction(context, ref, value, pause: false),
                    child: const Text('Resume Schedule'),
                  ),
                TextButton(
                  onPressed: () => context.push('/recurring/occurrences'),
                  child: const Text('View Occurrences'),
                ),
              ],
            );
          },
        ),
  );
  Future<void> _scheduleAction(
    BuildContext context,
    WidgetRef ref,
    RecurringSchedule value, {
    required bool pause,
  }) async {
    final ok =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text('${pause ? 'Pause' : 'Resume'} schedule?'),
            content: Text(
              pause
                  ? 'Future pending occurrences will be suppressed. Existing transactions remain unchanged.'
                  : 'The paused period will not be backfilled.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(pause ? 'Pause' : 'Resume'),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    await ref
        .read(recurringMutationProvider.notifier)
        .run(
          () => pause
              ? ref.read(recurringRepositoryProvider).pause(value.id)
              : ref.read(recurringRepositoryProvider).resume(value.id),
          financial: false,
          scheduleId: value.id,
        );
  }
}

class RecurringOccurrenceDetailScreen extends ConsumerWidget {
  const RecurringOccurrenceDetailScreen({
    required this.occurrenceId,
    super.key,
  });
  final int occurrenceId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Page(
    title: 'Occurrence Details',
    child: ref
        .watch(recurringOccurrenceProvider(occurrenceId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _State(
            'Unable to load occurrence',
            onRetry: () =>
                ref.invalidate(recurringOccurrenceProvider(occurrenceId)),
          ),
          data: (value) {
            final lookup = ref.watch(recurringLookupsProvider).asData?.value;
            return ListView(
              padding: const EdgeInsets.fromLTRB(23, 22, 23, 100),
              children: [
                _Summary(
                  title: value.name,
                  rows: {
                    'Scheduled date': FinMateFormatters.date(value.date),
                    'Type': value.type.name.toUpperCase(),
                    'Amount': FinMateFormatters.money(value.amount),
                    'Account':
                        lookup?.accountName(value.accountId) ??
                        'Account #${value.accountId}',
                    'Category':
                        lookup?.categoryName(value.categoryId) ??
                        'Category #${value.categoryId}',
                    'State': value.displayState,
                    'Schedule revision': '${value.scheduleRevision}',
                  },
                ),
                const SizedBox(height: 16),
                if (value.status == RecurringOccurrenceStatus.pending) ...[
                  FilledButton(
                    onPressed: () => context.push(
                      '/recurring/occurrences/${value.id}/confirm',
                    ),
                    child: const Text('Confirm Occurrence'),
                  ),
                  OutlinedButton(
                    onPressed: () => _skip(context, ref, value),
                    child: const Text('Skip Occurrence'),
                  ),
                ],
                if (value.status == RecurringOccurrenceStatus.skipped)
                  FilledButton(
                    onPressed: () => ref
                        .read(recurringMutationProvider.notifier)
                        .run(
                          () => ref
                              .read(recurringRepositoryProvider)
                              .reopen(value.id),
                          financial: false,
                          occurrenceId: value.id,
                          scheduleId: value.scheduleId,
                        ),
                    child: const Text('Reopen Occurrence'),
                  ),
                if (value.transaction != null)
                  FilledButton(
                    onPressed: () =>
                        context.push('/transactions/${value.transaction!.id}'),
                    child: const Text('View Linked Transaction'),
                  ),
                if (value.status == RecurringOccurrenceStatus.suppressed)
                  const _State('This occurrence is suppressed and read-only.'),
              ],
            );
          },
        ),
  );
  Future<void> _skip(
    BuildContext context,
    WidgetRef ref,
    RecurringOccurrence value,
  ) async {
    final ok =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Skip occurrence?'),
            content: const Text(
              'Skipping does not create income or expense. The occurrence remains in history.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Skip'),
              ),
            ],
          ),
        ) ??
        false;
    if (ok) {
      await ref
          .read(recurringMutationProvider.notifier)
          .run(
            () => ref.read(recurringRepositoryProvider).skip(value.id),
            financial: false,
            occurrenceId: value.id,
            scheduleId: value.scheduleId,
          );
    }
  }
}

class RecurringScheduleFormScreen extends ConsumerStatefulWidget {
  const RecurringScheduleFormScreen({this.scheduleId, super.key});
  final int? scheduleId;
  @override
  ConsumerState<RecurringScheduleFormScreen> createState() =>
      _ScheduleFormState();
}

class _ScheduleFormState extends ConsumerState<RecurringScheduleFormScreen> {
  final name = TextEditingController(), amount = TextEditingController();
  RecurringType type = RecurringType.expense;
  RecurringFrequency frequency = RecurringFrequency.monthly;
  int? accountId, categoryId;
  DateTime? startDate, endDate;
  RecurringSchedule? original;
  bool initialized = false;
  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    super.dispose();
  }

  void init(RecurringSchedule? value) {
    if (initialized) return;
    initialized = true;
    original = value;
    if (value != null) {
      name.text = value.name;
      amount.text = value.amount;
      type = value.type;
      frequency = value.frequency;
      accountId = value.accountId;
      categoryId = value.categoryId;
      startDate = value.startDate;
      endDate = value.endDate;
    } else {
      startDate = DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<RecurringSchedule?> schedule = widget.scheduleId == null
        ? const AsyncData<RecurringSchedule?>(null)
        : ref
              .watch(recurringScheduleProvider(widget.scheduleId!))
              .whenData((v) => v);
    return _Page(
      title: widget.scheduleId == null ? 'Create Schedule' : 'Edit Schedule',
      child: schedule.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const _State('Unable to load schedule'),
        data: (value) {
          init(value);
          final lookup = ref.watch(recurringLookupsProvider);
          return lookup.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const _State('Unable to load accounts or categories'),
            data: (lookups) => ListView(
              padding: const EdgeInsets.fromLTRB(23, 22, 23, 100),
              children: [
                SegmentedButton<RecurringType>(
                  segments: const [
                    ButtonSegment(
                      value: RecurringType.expense,
                      label: Text('Expense'),
                    ),
                    ButtonSegment(
                      value: RecurringType.income,
                      label: Text('Income'),
                    ),
                  ],
                  selected: {type},
                  showSelectedIcon: false,
                  onSelectionChanged: original == null
                      ? (v) => setState(() {
                          type = v.first;
                          categoryId = null;
                        })
                      : null,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Schedule Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
                const SizedBox(height: 12),
                TransactionAccountDropdown(
                  label: 'Account',
                  accounts: lookups.accounts.values.toList(),
                  value: accountId,
                  onChanged: (v) => setState(() => accountId = v),
                ),
                const SizedBox(height: 12),
                TransactionCategoryDropdown(
                  label: 'Category',
                  categories: type == RecurringType.expense
                      ? lookups.expenseCategories
                      : lookups.incomeCategories,
                  value: categoryId,
                  onChanged: (v) => setState(() => categoryId = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<RecurringFrequency>(
                  initialValue: frequency,
                  decoration: const InputDecoration(labelText: 'Frequency'),
                  items: RecurringFrequency.values
                      .map(
                        (v) => DropdownMenuItem(
                          value: v,
                          child: Text(v.name.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => frequency = v!),
                ),
                const SizedBox(height: 12),
                _DateField(
                  label: 'Start Date',
                  value: startDate,
                  onChanged: (v) => setState(() => startDate = v),
                ),
                const SizedBox(height: 12),
                _DateField(
                  label: 'End Date (Optional)',
                  value: endDate,
                  clearable: true,
                  onChanged: (v) => setState(() => endDate = v),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: ref.watch(recurringMutationProvider).submitting
                      ? null
                      : () => submit(context),
                  child: Text(
                    widget.scheduleId == null
                        ? 'Create Schedule'
                        : 'Save Changes',
                  ),
                ),
                if (ref.watch(recurringMutationProvider).error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      ref.watch(recurringMutationProvider).unknown
                          ? 'Result not confirmed. Refresh schedules before submitting again.'
                          : 'Unable to save schedule.',
                      style: const TextStyle(color: FinMateColors.error),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> submit(BuildContext context) async {
    if (name.text.trim().isEmpty ||
        amount.text.trim().isEmpty ||
        accountId == null ||
        categoryId == null ||
        startDate == null ||
        (endDate != null && endDate!.isBefore(startDate!))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review the required fields and date range.'),
        ),
      );
      return;
    }
    final payload = <String, dynamic>{
      'name': name.text.trim(),
      'amount': amount.text.trim(),
      'account_id': accountId,
      'category_id': categoryId,
      'frequency': frequency.name.toUpperCase(),
      'start_date': _date(startDate!),
      if (original != null || endDate != null)
        'end_date': endDate == null ? null : _date(endDate!),
    };
    if (original == null) payload['transaction_type'] = type.name.toUpperCase();
    final result = await ref
        .read(recurringMutationProvider.notifier)
        .run(
          () => original == null
              ? ref.read(recurringRepositoryProvider).createSchedule(payload)
              : ref
                    .read(recurringRepositoryProvider)
                    .updateSchedule(original!.id, _changed(payload, original!)),
          financial: false,
          scheduleId: original?.id,
        );
    if (result != null && context.mounted) context.go('/transactions');
  }
}

class RecurringConfirmationScreen extends ConsumerStatefulWidget {
  const RecurringConfirmationScreen({required this.occurrenceId, super.key});
  final int occurrenceId;
  @override
  ConsumerState<RecurringConfirmationScreen> createState() =>
      _ConfirmationState();
}

class _ConfirmationState extends ConsumerState<RecurringConfirmationScreen> {
  bool adjust = false, initialized = false;
  int? accountId;
  DateTime? date;
  final amount = TextEditingController(), note = TextEditingController();
  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    title: 'Confirm Occurrence',
    child: ref
        .watch(recurringOccurrenceProvider(widget.occurrenceId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _State(
            'Unable to load occurrence',
            onRetry: () => ref.invalidate(
              recurringOccurrenceProvider(widget.occurrenceId),
            ),
          ),
          data: (value) {
            if (!initialized) {
              initialized = true;
              accountId = value.accountId;
              date = value.date;
              amount.text = value.amount;
            }
            final lookups = ref.watch(recurringLookupsProvider).asData?.value;
            final mutation = ref.watch(recurringMutationProvider);
            final future = date != null && date!.isAfter(DateTime.now());
            return ListView(
              padding: const EdgeInsets.fromLTRB(23, 22, 23, 100),
              children: [
                _Summary(
                  title: value.name,
                  rows: {
                    'Type': value.type.name.toUpperCase(),
                    'Amount': FinMateFormatters.money(amount.text),
                    'Account':
                        lookups?.accountName(accountId!) ??
                        'Account #$accountId',
                    'Category':
                        lookups?.categoryName(value.categoryId) ??
                        'Category #${value.categoryId}',
                    'Scheduled date': FinMateFormatters.date(value.date),
                    'Transaction date': FinMateFormatters.date(date!),
                  },
                ),
                if (future)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'This creates a future-dated transaction. Current balance and actual reports follow the transaction date.',
                      style: TextStyle(color: FinMateColors.oceanBlue),
                    ),
                  ),
                ExpansionTile(
                  key: const Key('adjust-details'),
                  title: const Text('Adjust details'),
                  initiallyExpanded: adjust,
                  onExpansionChanged: (v) => setState(() => adjust = v),
                  children: [
                    if (lookups != null)
                      TransactionAccountDropdown(
                        label: 'Account',
                        accounts: lookups.accounts.values.toList(),
                        value: accountId,
                        onChanged: (v) => setState(() => accountId = v),
                      ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Amount'),
                    ),
                    const SizedBox(height: 10),
                    _DateField(
                      label: 'Transaction Date',
                      value: date,
                      onChanged: (v) => setState(() => date = v),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: note,
                      decoration: const InputDecoration(
                        labelText: 'Note (Optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('confirm-occurrence'),
                  onPressed: mutation.submitting || mutation.unknown
                      ? null
                      : () => confirm(context, value),
                  child: const Text('Confirm Occurrence'),
                ),
                if (mutation.unknown) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Confirmation result is unknown. Refresh status before trying again.',
                  ),
                  OutlinedButton(
                    onPressed: reconcile,
                    child: const Text('Refresh Status'),
                  ),
                ],
                if (mutation.error != null && !mutation.unknown)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'Confirmation was not completed.',
                      style: TextStyle(color: FinMateColors.error),
                    ),
                  ),
              ],
            );
          },
        ),
  );
  Future<void> confirm(BuildContext context, RecurringOccurrence value) async {
    final payload = <String, dynamic>{};
    if (accountId != value.accountId) payload['account_id'] = accountId;
    if (amount.text.trim() != value.amount) {
      payload['amount'] = amount.text.trim();
    }
    if (_date(date!) != _date(value.date)) {
      payload['transaction_date'] = '${_date(date!)} 00:00:00';
    }
    if (note.text.trim().isNotEmpty) payload['note'] = note.text.trim();
    final result = await ref
        .read(recurringMutationProvider.notifier)
        .run(
          () =>
              ref.read(recurringRepositoryProvider).confirm(value.id, payload),
          financial: true,
          occurrenceId: value.id,
          scheduleId: value.scheduleId,
        );
    if (result != null && context.mounted) {
      context.go('/recurring/occurrences/${value.id}');
    }
  }

  Future<void> reconcile() async {
    ref.invalidate(recurringOccurrenceProvider(widget.occurrenceId));
    try {
      final occurrence = await ref.read(
        recurringOccurrenceProvider(widget.occurrenceId).future,
      );
      if (!mounted) return;
      if (occurrence.status == RecurringOccurrenceStatus.confirmed) {
        context.go('/recurring/occurrences/${occurrence.id}');
      } else {
        ref.read(recurringMutationProvider.notifier).reset();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Still pending. Review the details before retrying.'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to refresh occurrence status.')),
      );
    }
  }
}

class RecurringForecastScreen extends ConsumerWidget {
  const RecurringForecastScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Page(
    title: '30-day Forecast',
    child: ref
        .watch(recurringForecastProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _State(
            'Unable to load forecast',
            onRetry: () => ref.invalidate(recurringForecastProvider),
          ),
          data: (value) {
            final lookup = ref.watch(recurringLookupsProvider).asData?.value;
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(recurringForecastProvider);
                await ref.read(recurringForecastProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(23, 22, 23, 100),
                children: [
                  Text(
                    '${FinMateFormatters.date(value.from)} – ${FinMateFormatters.date(value.through)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  if (value.warnings.isNotEmpty) ...[
                    Text(
                      'Deficit Warnings',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    for (final warning in value.warnings)
                      Card(
                        color: const Color(0xFFFFE0B2),
                        child: ListTile(
                          leading: const Icon(Icons.warning_amber),
                          title: Text(
                            lookup?.accountName(warning.accountId) ??
                                'Account #${warning.accountId}',
                          ),
                          subtitle: Text(
                            '${FinMateFormatters.date(warning.expectedDate)} • Projected ${FinMateFormatters.money(warning.projectedBalance)}',
                          ),
                          trailing: Text(
                            FinMateFormatters.money(warning.deficitAmount),
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    'Projected Accounts',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final account in value.accounts)
                    Card(
                      child: ListTile(
                        title: Text(
                          lookup?.accountName(account.accountId) ??
                              'Account #${account.accountId}',
                        ),
                        subtitle: Text(
                          'Current ${FinMateFormatters.money(account.currentBalance)}',
                        ),
                        trailing: Text(
                          FinMateFormatters.money(account.projectedBalance),
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Text('Events', style: Theme.of(context).textTheme.titleLarge),
                  if (value.events.isEmpty)
                    const _State('No forecast events')
                  else
                    for (final event in value.events)
                      Card(
                        child: ListTile(
                          leading: Icon(
                            event.kind == 'ACTUAL'
                                ? Icons.receipt_long
                                : Icons.event_repeat,
                          ),
                          title: Text(
                            event.name ??
                                (event.kind == 'ACTUAL'
                                    ? 'Future actual transaction'
                                    : 'Recurring event'),
                          ),
                          subtitle: Text(
                            '${FinMateFormatters.date(event.date)} • ${event.kind}${event.isVirtual ? ' • VIRTUAL' : ''}',
                          ),
                          trailing: Text(FinMateFormatters.money(event.amount)),
                          onTap: event.transactionId != null
                              ? () => context.push(
                                  '/transactions/${event.transactionId}',
                                )
                              : event.occurrenceId != null
                              ? () => context.push(
                                  '/recurring/occurrences/${event.occurrenceId}',
                                )
                              : null,
                        ),
                      ),
                ],
              ),
            );
          },
        ),
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FinMateColors.babyBlue,
    body: Column(
      children: [
        AccountsHeader(
          title: title,
          onBack: () => Navigator.canPop(context)
              ? context.pop()
              : context.go('/transactions'),
        ),
        Expanded(child: FinMateContentSurface(child: child)),
      ],
    ),
  );
}

class _State extends StatelessWidget {
  const _State(this.text, {this.onRetry});
  final String text;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Try Again')),
        ],
      ),
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.title, required this.rows});
  final String title;
  final Map<String, String> rows;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        for (final row in rows.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(row.key)),
                Expanded(child: Text(row.value, textAlign: TextAlign.end)),
              ],
            ),
          ),
      ],
    ),
  );
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.clearable = false,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool clearable;
  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(labelText: label),
    child: Row(
      children: [
        Expanded(
          child: Text(
            value == null ? 'Not set' : FinMateFormatters.date(value!),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.calendar_month),
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) onChanged(picked);
          },
        ),
        if (clearable && value != null)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => onChanged(null),
          ),
      ],
    ),
  );
}

String _date(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
Map<String, dynamic> _changed(
  Map<String, dynamic> payload,
  RecurringSchedule original,
) {
  final old = <String, dynamic>{
    'name': original.name,
    'amount': original.amount,
    'account_id': original.accountId,
    'category_id': original.categoryId,
    'frequency': original.frequency.name.toUpperCase(),
    'start_date': _date(original.startDate),
    'end_date': original.endDate == null ? null : _date(original.endDate!),
  };
  return {
    for (final e in payload.entries)
      if (old[e.key] != e.value) e.key: e.value,
  };
}
