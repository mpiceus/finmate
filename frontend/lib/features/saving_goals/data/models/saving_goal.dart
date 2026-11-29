enum SavingGoalStatus {
  inProgress('IN_PROGRESS'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  const SavingGoalStatus(this.wireValue);
  final String wireValue;
  static SavingGoalStatus parse(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () => throw FormatException('Unknown saving goal status: $value'),
  );
}

enum GoalPlanningStatus {
  onTrack('ON_TRACK'),
  targetReached('TARGET_REACHED'),
  overdue('OVERDUE'),
  atRisk('AT_RISK'),
  notFeasible('NOT_FEASIBLE'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  const GoalPlanningStatus(this.wireValue);
  final String wireValue;
  static GoalPlanningStatus parse(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () => throw FormatException('Unknown goal planning status: $value'),
  );
}

class GoalBudgetAllocation {
  const GoalBudgetAllocation({required this.values});
  final Map<String, dynamic> values;
  factory GoalBudgetAllocation.fromJson(Map<String, dynamic> json) =>
      GoalBudgetAllocation(values: Map.unmodifiable(json));
}

class GoalProjection {
  const GoalProjection({
    required this.savedAmount,
    required this.remainingAmount,
    required this.progressPercentage,
    required this.targetReached,
    required this.remainingDays,
    required this.requiredDailySaving,
    required this.planningStatus,
    required this.forecastBasis,
    required this.budgetAllocations,
  });
  final String savedAmount;
  final String remainingAmount;
  final String progressPercentage;
  final bool targetReached;
  final int? remainingDays;
  final String? requiredDailySaving;
  final GoalPlanningStatus planningStatus;
  final String? forecastBasis;
  final List<GoalBudgetAllocation> budgetAllocations;

  factory GoalProjection.fromJson(Map<String, dynamic> json) => GoalProjection(
    savedAmount: goalDecimal(json, 'saved_amount'),
    remainingAmount: goalDecimal(json, 'remaining_amount'),
    progressPercentage: goalDecimal(json, 'progress_percentage'),
    targetReached: goalBool(json, 'target_reached'),
    remainingDays: json['remaining_days'] == null
        ? null
        : goalInt(json, 'remaining_days'),
    requiredDailySaving: json['required_daily_saving'] == null
        ? null
        : goalDecimal(json, 'required_daily_saving'),
    planningStatus: GoalPlanningStatus.parse(json['planning_status']),
    forecastBasis: json['forecast_basis']?.toString(),
    budgetAllocations: goalMapList(
      json,
      'budget_allocations',
    ).map(GoalBudgetAllocation.fromJson).toList(growable: false),
  );
}

class SavingGoal {
  const SavingGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.startDate,
    required this.deadline,
    required this.description,
    required this.status,
    required this.summary,
  });
  final int id;
  final String name;
  final String targetAmount;
  final DateTime startDate;
  final DateTime? deadline;
  final String? description;
  final SavingGoalStatus status;
  final GoalProjection summary;
  bool get canMutate => status == SavingGoalStatus.inProgress;

  factory SavingGoal.fromJson(Map<String, dynamic> json) {
    final raw = json['summary'];
    if (raw is! Map) throw const FormatException('Invalid goal summary');
    return SavingGoal(
      id: goalInt(json, 'goal_id'),
      name: goalString(json, 'name'),
      targetAmount: goalDecimal(json, 'target_amount'),
      startDate: goalDate(json, 'start_date'),
      deadline: json['deadline'] == null ? null : goalDate(json, 'deadline'),
      description: json['description']?.toString(),
      status: SavingGoalStatus.parse(json['status']),
      summary: GoalProjection.fromJson(Map<String, dynamic>.from(raw)),
    );
  }
}

class GoalContribution {
  const GoalContribution({
    required this.id,
    required this.goalId,
    required this.accountId,
    required this.amount,
    required this.date,
    required this.note,
    required this.entryType,
    required this.sourceContributionId,
  });
  final int id;
  final int goalId;
  final int accountId;
  final String amount;
  final DateTime date;
  final String? note;
  final String entryType;
  final int? sourceContributionId;
  bool get isRelease => entryType == 'RELEASE';
  factory GoalContribution.fromJson(Map<String, dynamic> json) {
    final type = goalString(json, 'entry_type');
    if (type != 'CONTRIBUTION' && type != 'RELEASE') {
      throw FormatException('Unknown contribution entry type: $type');
    }
    return GoalContribution(
      id: goalInt(json, 'contribution_id'),
      goalId: goalInt(json, 'goal_id'),
      accountId: goalInt(json, 'account_id'),
      amount: goalDecimal(json, 'amount'),
      date: goalDate(json, 'contribution_date'),
      note: json['note']?.toString(),
      entryType: type,
      sourceContributionId: json['source_contribution_id'] == null
          ? null
          : goalInt(json, 'source_contribution_id'),
    );
  }
}

class ReservationAccount {
  const ReservationAccount({
    required this.accountId,
    required this.accountName,
    required this.currentBalance,
    required this.reservedBalance,
    required this.availableBalance,
    this.reservationShortfall,
  });
  final int accountId;
  final String accountName;
  final String currentBalance;
  final String reservedBalance;
  final String availableBalance;
  final String? reservationShortfall;
  factory ReservationAccount.fromJson(Map<String, dynamic> json) =>
      ReservationAccount(
        accountId: goalInt(json, 'account_id'),
        accountName:
            json['account_name']?.toString() ??
            'Account #${goalInt(json, 'account_id')}',
        currentBalance: goalDecimal(json, 'current_balance'),
        reservedBalance: goalDecimal(json, 'reserved_balance'),
        availableBalance: goalDecimal(json, 'available_balance'),
        reservationShortfall: json['reservation_shortfall'] == null
            ? null
            : goalDecimal(json, 'reservation_shortfall'),
      );
}

int goalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) throw FormatException('Invalid $key');
  return parsed;
}

String goalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) throw FormatException('Invalid $key');
  return value;
}

String goalDecimal(Map<String, dynamic> json, String key) {
  final value = json[key]?.toString();
  if (value == null || !RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(value)) {
    throw FormatException('Invalid $key');
  }
  return value;
}

bool goalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! bool) throw FormatException('Invalid $key');
  return value;
}

DateTime goalDate(Map<String, dynamic> json, String key) {
  final value = goalString(json, key);
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    throw FormatException('Invalid $key');
  }
  return DateTime.parse(value);
}

List<Map<String, dynamic>> goalMapList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! List) throw FormatException('Invalid $key');
  return value
      .map((item) {
        if (item is! Map) throw FormatException('Invalid $key item');
        return Map<String, dynamic>.from(item);
      })
      .toList(growable: false);
}
