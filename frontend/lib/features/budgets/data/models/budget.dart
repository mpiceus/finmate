enum BudgetStatus {
  active('ACTIVE'),
  inactive('INACTIVE');

  const BudgetStatus(this.wireValue);
  final String wireValue;
  static BudgetStatus parse(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () => throw FormatException('Unknown budget status: $value'),
  );
}

enum BudgetWarningStatus {
  normal('NORMAL'),
  warning('WARNING'),
  exceeded('EXCEEDED');

  const BudgetWarningStatus(this.wireValue);
  final String wireValue;
  static BudgetWarningStatus parse(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () =>
        throw FormatException('Unknown budget warning status: $value'),
  );
}

class BudgetPlanningWarning {
  const BudgetPlanningWarning({
    required this.code,
    required this.message,
    required this.suggestion,
  });
  final String code;
  final String message;
  final String suggestion;
  factory BudgetPlanningWarning.fromJson(Map<String, dynamic> json) =>
      BudgetPlanningWarning(
        code: _string(json, 'code'),
        message: _string(json, 'message'),
        suggestion: _string(json, 'suggestion'),
      );
}

class BudgetSummary {
  const BudgetSummary({
    required this.limitAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usagePercentage,
    required this.warningStatus,
    required this.totalGoalAllocation,
    required this.effectiveBudget,
    required this.remainingEffectiveBudget,
    required this.remainingBudgetDays,
    required this.dailySpendingCapacity,
    required this.goalAllocations,
    required this.goalAllocationHistoricalSnapshot,
    required this.planningWarnings,
  });
  final String limitAmount;
  final String spentAmount;
  final String remainingAmount;
  final String usagePercentage;
  final BudgetWarningStatus warningStatus;
  final String totalGoalAllocation;
  final String effectiveBudget;
  final String remainingEffectiveBudget;
  final int remainingBudgetDays;
  final String? dailySpendingCapacity;
  final List<Map<String, dynamic>> goalAllocations;
  final Object? goalAllocationHistoricalSnapshot;
  final List<BudgetPlanningWarning> planningWarnings;

  factory BudgetSummary.fromJson(Map<String, dynamic> json) => BudgetSummary(
    limitAmount: _decimal(json, 'limit_amount'),
    spentAmount: _decimal(json, 'spent_amount'),
    remainingAmount: _decimal(json, 'remaining_amount'),
    usagePercentage: _decimal(json, 'usage_percentage'),
    warningStatus: BudgetWarningStatus.parse(json['warning_status']),
    totalGoalAllocation: _decimal(json, 'total_goal_allocation'),
    effectiveBudget: _decimal(json, 'effective_budget'),
    remainingEffectiveBudget: _decimal(json, 'remaining_effective_budget'),
    remainingBudgetDays: _integer(json, 'remaining_budget_days'),
    dailySpendingCapacity: json['daily_spending_capacity'] == null
        ? null
        : _decimal(json, 'daily_spending_capacity'),
    goalAllocations: _mapList(json, 'goal_allocations'),
    goalAllocationHistoricalSnapshot:
        json['goal_allocation_historical_snapshot'],
    planningWarnings: _mapList(
      json,
      'planning_warnings',
    ).map(BudgetPlanningWarning.fromJson).toList(growable: false),
  );
}

class Budget {
  const Budget({
    required this.id,
    required this.name,
    required this.limitAmount,
    required this.startDate,
    required this.endDate,
    required this.alertThreshold,
    required this.status,
    required this.summary,
  });
  final int id;
  final String name;
  final String limitAmount;
  final DateTime startDate;
  final DateTime endDate;
  final String alertThreshold;
  final BudgetStatus status;
  final BudgetSummary? summary;
  bool get hasEnded => endDate.isBefore(
    DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
  );
  factory Budget.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'];
    if (summary != null && summary is! Map) {
      throw const FormatException('Invalid budget summary');
    }
    return Budget(
      id: _integer(json, 'budget_id'),
      name: _string(json, 'name'),
      limitAmount: _decimal(json, 'limit_amount'),
      startDate: _date(json, 'start_date'),
      endDate: _date(json, 'end_date'),
      alertThreshold: _decimal(json, 'alert_threshold'),
      status: BudgetStatus.parse(json['status']),
      summary: summary == null
          ? null
          : BudgetSummary.fromJson(Map<String, dynamic>.from(summary)),
    );
  }
}

int _integer(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is String) return int.parse(value);
  throw FormatException('Invalid $key');
}

String _string(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Invalid $key');
}

String _decimal(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(value)) {
    return value;
  }
  if (value is int) return value.toString();
  throw FormatException('Invalid $key');
}

DateTime _date(Map<String, dynamic> json, String key) {
  final raw = _string(json, key);
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) {
    throw FormatException('Invalid $key');
  }
  return DateTime.parse(raw);
}

List<Map<String, dynamic>> _mapList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! List) throw FormatException('Invalid $key');
  return value
      .map((item) {
        if (item is! Map) throw FormatException('Invalid $key item');
        return Map<String, dynamic>.from(item);
      })
      .toList(growable: false);
}
