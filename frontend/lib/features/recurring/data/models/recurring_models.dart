import '../../../transactions/data/models/transaction.dart';

enum RecurringType { income, expense }

enum ForecastEventType { income, expense, transfer }

enum RecurringFrequency { daily, weekly, monthly, yearly }

enum RecurringScheduleStatus { active, paused, completed }

enum RecurringOccurrenceStatus { pending, confirmed, skipped, suppressed }

T _enum<T extends Enum>(List<T> values, Object? raw, String field) {
  if (raw is! String) throw FormatException('Invalid $field');
  return values.firstWhere(
    (value) => value.name.toUpperCase() == raw,
    orElse: () => throw FormatException('Unknown $field: $raw'),
  );
}

String _money(Object? raw, String field) {
  final value = raw?.toString();
  if (value == null || !RegExp(r'^-?\d+(?:\.\d{1,2})?$').hasMatch(value)) {
    throw FormatException('Invalid $field');
  }
  return value;
}

DateTime _date(Object? raw, String field) {
  if (raw is! String) throw FormatException('Invalid $field');
  return DateTime.parse(raw);
}

class RecurringSchedule {
  const RecurringSchedule({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.name,
    required this.type,
    required this.amount,
    required this.frequency,
    required this.startDate,
    required this.status,
    required this.revision,
    this.endDate,
    this.nextOccurrence,
  });
  factory RecurringSchedule.fromJson(Map<String, dynamic> json) =>
      RecurringSchedule(
        id: json['schedule_id'] as int,
        accountId: json['account_id'] as int,
        categoryId: json['category_id'] as int,
        name: json['name'] as String,
        type: _enum(RecurringType.values, json['transaction_type'], 'type'),
        amount: _money(json['amount'], 'amount'),
        frequency: _enum(
          RecurringFrequency.values,
          json['frequency'],
          'frequency',
        ),
        startDate: _date(json['start_date'], 'start_date'),
        endDate: json['end_date'] == null
            ? null
            : _date(json['end_date'], 'end_date'),
        nextOccurrence: json['next_occurrence'] == null
            ? null
            : _date(json['next_occurrence'], 'next_occurrence'),
        status: _enum(RecurringScheduleStatus.values, json['status'], 'status'),
        revision: json['revision'] as int,
      );
  final int id;
  final int accountId;
  final int categoryId;
  final String name;
  final RecurringType type;
  final String amount;
  final RecurringFrequency frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? nextOccurrence;
  final RecurringScheduleStatus status;
  final int revision;
}

class RecurringOccurrence {
  const RecurringOccurrence({
    required this.id,
    required this.scheduleId,
    required this.date,
    required this.status,
    required this.displayState,
    required this.name,
    required this.type,
    required this.amount,
    required this.accountId,
    required this.categoryId,
    required this.scheduleRevision,
    this.transaction,
  });
  factory RecurringOccurrence.fromJson(Map<String, dynamic> json) {
    final transaction = json['transaction'];
    return RecurringOccurrence(
      id: json['occurrence_id'] as int,
      scheduleId: json['schedule_id'] as int,
      date: _date(json['occurrence_date'], 'occurrence_date'),
      status: _enum(RecurringOccurrenceStatus.values, json['status'], 'status'),
      displayState: json['display_state'] as String,
      name: json['name'] as String,
      type: _enum(RecurringType.values, json['transaction_type'], 'type'),
      amount: _money(json['amount'], 'amount'),
      accountId: json['account_id'] as int,
      categoryId: json['category_id'] as int,
      scheduleRevision: json['schedule_revision'] as int,
      transaction: transaction == null
          ? null
          : Transaction.fromJson(Map<String, dynamic>.from(transaction as Map)),
    );
  }
  final int id;
  final int scheduleId;
  final DateTime date;
  final RecurringOccurrenceStatus status;
  final String displayState;
  final String name;
  final RecurringType type;
  final String amount;
  final int accountId;
  final int categoryId;
  final int scheduleRevision;
  final Transaction? transaction;
}

class RecurringPagination {
  const RecurringPagination(
    this.currentPage,
    this.perPage,
    this.total,
    this.lastPage,
  );
  factory RecurringPagination.fromJson(Map<String, dynamic> json) =>
      RecurringPagination(
        json['current_page'] as int,
        json['per_page'] as int,
        json['total'] as int,
        json['last_page'] as int,
      );
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  bool get hasMore => currentPage < lastPage;
}

class RecurringPage<T> {
  const RecurringPage(this.items, this.pagination);
  final List<T> items;
  final RecurringPagination pagination;
}

class ForecastAccount {
  const ForecastAccount(
    this.accountId,
    this.currentBalance,
    this.projectedBalance,
  );
  factory ForecastAccount.fromJson(Map<String, dynamic> json) =>
      ForecastAccount(
        json['account_id'] as int,
        _money(json['current_balance'], 'current_balance'),
        _money(json['projected_balance'], 'projected_balance'),
      );
  final int accountId;
  final String currentBalance;
  final String projectedBalance;
}

class ForecastEvent {
  const ForecastEvent({
    required this.kind,
    required this.date,
    required this.type,
    required this.amount,
    required this.accountId,
    required this.materialized,
    this.name,
    this.occurrenceId,
    this.scheduleId,
    this.transactionId,
    this.projectedBalance,
  });
  factory ForecastEvent.fromJson(Map<String, dynamic> json) => ForecastEvent(
    kind: json['kind'] as String,
    date: _date(json['date'], 'date'),
    type: _enum(ForecastEventType.values, json['type'], 'type'),
    amount: _money(json['amount'], 'amount'),
    accountId: json['account_id'] as int,
    materialized: json['kind'] == 'ACTUAL' || json['materialized'] == true,
    name: json['name'] as String?,
    occurrenceId: json['occurrence_id'] as int?,
    scheduleId: json['schedule_id'] as int?,
    transactionId: json['transaction_id'] as int?,
    projectedBalance: json['projected_balance'] == null
        ? null
        : _money(json['projected_balance'], 'projected_balance'),
  );
  final String kind;
  final DateTime date;
  final ForecastEventType type;
  final String amount;
  final int accountId;
  final bool materialized;
  final String? name;
  final int? occurrenceId;
  final int? scheduleId;
  final int? transactionId;
  final String? projectedBalance;
  bool get isVirtual => kind == 'PROJECTED' && !materialized;
}

class ForecastWarning {
  const ForecastWarning({
    required this.accountId,
    required this.expectedDate,
    required this.projectedBalance,
    required this.deficitAmount,
    this.occurrenceId,
    this.scheduleId,
    this.scheduleName,
  });
  factory ForecastWarning.fromJson(Map<String, dynamic> json) =>
      ForecastWarning(
        accountId: json['account_id'] as int,
        expectedDate: _date(json['expected_date'], 'expected_date'),
        projectedBalance: _money(
          json['projected_balance'],
          'projected_balance',
        ),
        deficitAmount: _money(json['deficit_amount'], 'deficit_amount'),
        occurrenceId: json['occurrence_id'] as int?,
        scheduleId: json['schedule_id'] as int?,
        scheduleName: json['schedule_name'] as String?,
      );
  final int accountId;
  final DateTime expectedDate;
  final String projectedBalance;
  final String deficitAmount;
  final int? occurrenceId;
  final int? scheduleId;
  final String? scheduleName;
}

class RecurringForecast {
  const RecurringForecast({
    required this.timezone,
    required this.from,
    required this.through,
    required this.accounts,
    required this.events,
    required this.warnings,
  });
  factory RecurringForecast.fromJson(Map<String, dynamic> json) {
    List<T> parse<T>(String key, T Function(Map<String, dynamic>) read) {
      final raw = json[key];
      if (raw is! List) throw FormatException('Invalid $key');
      return raw
          .map((e) => read(Map<String, dynamic>.from(e as Map)))
          .toList(growable: false);
    }

    return RecurringForecast(
      timezone: json['timezone'] as String,
      from: _date(json['from'], 'from'),
      through: _date(json['through'], 'through'),
      accounts: parse('accounts', ForecastAccount.fromJson),
      events: parse('events', ForecastEvent.fromJson),
      warnings: parse('warnings', ForecastWarning.fromJson),
    );
  }
  final String timezone;
  final DateTime from;
  final DateTime through;
  final List<ForecastAccount> accounts;
  final List<ForecastEvent> events;
  final List<ForecastWarning> warnings;
}

class RecurringReport {
  const RecurringReport({
    required this.confirmedIncome,
    required this.confirmedExpense,
    required this.netCashFlow,
    required this.transactionCount,
    required this.upcomingCount,
    required this.dueCount,
    required this.overdueCount,
  });
  factory RecurringReport.fromJson(Map<String, dynamic> json) {
    final actual = json['actual'];
    final occurrences = json['occurrences'];
    if (actual is! Map || occurrences is! Map) {
      throw const FormatException('Invalid recurring report');
    }
    return RecurringReport(
      confirmedIncome: _money(actual['confirmed_income'], 'confirmed_income'),
      confirmedExpense: _money(
        actual['confirmed_expense'],
        'confirmed_expense',
      ),
      netCashFlow: _money(actual['net_cash_flow'], 'net_cash_flow'),
      transactionCount: actual['transaction_count'] as int,
      upcomingCount: occurrences['upcoming_count'] as int,
      dueCount: occurrences['due_count'] as int,
      overdueCount: occurrences['overdue_count'] as int,
    );
  }
  final String confirmedIncome;
  final String confirmedExpense;
  final String netCashFlow;
  final int transactionCount;
  final int upcomingCount;
  final int dueCount;
  final int overdueCount;
}
