enum ReportPeriodKind { daily, weekly, monthly, yearly }

class ReportPeriod {
  const ReportPeriod(this.kind, this.anchor);
  final ReportPeriodKind kind;
  final DateTime anchor;

  DateTime get from => switch (kind) {
    ReportPeriodKind.daily => DateTime(anchor.year, anchor.month, anchor.day),
    ReportPeriodKind.weekly => DateTime(
      anchor.year,
      anchor.month,
      anchor.day,
    ).subtract(Duration(days: anchor.weekday - DateTime.monday)),
    ReportPeriodKind.monthly => DateTime(anchor.year, anchor.month),
    ReportPeriodKind.yearly => DateTime(anchor.year),
  };
  DateTime get to => switch (kind) {
    ReportPeriodKind.daily => from,
    ReportPeriodKind.weekly => from.add(const Duration(days: 6)),
    ReportPeriodKind.monthly => DateTime(anchor.year, anchor.month + 1, 0),
    ReportPeriodKind.yearly => DateTime(anchor.year, 12, 31),
  };
  String get groupBy => kind == ReportPeriodKind.yearly ? 'month' : 'day';
  ReportPeriod move(int delta) => ReportPeriod(kind, switch (kind) {
    ReportPeriodKind.daily => anchor.add(Duration(days: delta)),
    ReportPeriodKind.weekly => anchor.add(Duration(days: 7 * delta)),
    ReportPeriodKind.monthly => DateTime(anchor.year, anchor.month + delta, 1),
    ReportPeriodKind.yearly => DateTime(anchor.year + delta, 1, 1),
  });
  ReportPeriod changeKind(ReportPeriodKind value) =>
      ReportPeriod(value, anchor);
  Map<String, dynamic> get query => {
    'date_from': reportDate(from),
    'date_to': reportDate(to),
    'group_by': groupBy,
  };
}

String reportDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

BigInt parseMoneyMinorUnits(String value) {
  final match = RegExp(r'^([+-]?)(\d+)(?:\.(\d{1,2}))?$').firstMatch(value);
  if (match == null) throw FormatException('Invalid decimal money: $value');
  final fraction = (match.group(3) ?? '').padRight(2, '0');
  final amount =
      BigInt.parse(match.group(2)!) * BigInt.from(100) +
      BigInt.parse(fraction.isEmpty ? '0' : fraction);
  return match.group(1) == '-' ? -amount : amount;
}

Map<String, dynamic> strictMap(Object? value, String name) {
  if (value is! Map) throw FormatException('Invalid $name');
  return Map<String, dynamic>.from(value);
}

String strictString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) throw FormatException('Invalid $key');
  return value;
}

int strictInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('Invalid $key');
  return value;
}

class CashFlowPoint {
  const CashFlowPoint({
    required this.period,
    required this.income,
    required this.expense,
    required this.net,
  });
  factory CashFlowPoint.fromJson(Map<String, dynamic> json) {
    final income = strictString(json, 'income');
    final expense = strictString(json, 'expense');
    final net = strictString(json, 'net_cash_flow');
    parseMoneyMinorUnits(income);
    parseMoneyMinorUnits(expense);
    parseMoneyMinorUnits(net);
    return CashFlowPoint(
      period: strictString(json, 'period'),
      income: income,
      expense: expense,
      net: net,
    );
  }
  final String period, income, expense, net;
}

class OverviewReport {
  const OverviewReport({
    required this.totalCurrentBalance,
    required this.totalReservedBalance,
    required this.totalAvailableBalance,
  });
  factory OverviewReport.fromJson(Map<String, dynamic> json) {
    final snapshot = strictMap(
      json['current_snapshot'],
      'overview current snapshot',
    );
    final current = strictString(snapshot, 'total_current_balance');
    final reserved = strictString(snapshot, 'total_reserved_balance');
    final available = strictString(snapshot, 'total_available_balance');
    parseMoneyMinorUnits(current);
    parseMoneyMinorUnits(reserved);
    parseMoneyMinorUnits(available);
    return OverviewReport(
      totalCurrentBalance: current,
      totalReservedBalance: reserved,
      totalAvailableBalance: available,
    );
  }
  final String totalCurrentBalance, totalReservedBalance, totalAvailableBalance;
}

class CashFlowReport {
  const CashFlowReport({
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashFlow,
    required this.series,
    required this.futureCount,
  });
  factory CashFlowReport.fromJson(Map<String, dynamic> json) {
    final raw = json['time_series'];
    if (raw is! List || json['future_dated_transactions'] is! int) {
      throw const FormatException('Invalid cash-flow report');
    }
    final income = strictString(json, 'total_income');
    final expense = strictString(json, 'total_expense');
    final net = strictString(json, 'net_cash_flow');
    parseMoneyMinorUnits(income);
    parseMoneyMinorUnits(expense);
    parseMoneyMinorUnits(net);
    return CashFlowReport(
      totalIncome: income,
      totalExpense: expense,
      netCashFlow: net,
      series: raw
          .map((e) => CashFlowPoint.fromJson(strictMap(e, 'cash-flow point')))
          .toList(growable: false),
      futureCount: json['future_dated_transactions'] as int,
    );
  }
  final String totalIncome, totalExpense, netCashFlow;
  final List<CashFlowPoint> series;
  final int futureCount;
}

class CategoryReportNode {
  const CategoryReportNode({
    required this.id,
    required this.name,
    required this.directAmount,
    required this.aggregateAmount,
    required this.percentage,
    required this.children,
  });
  factory CategoryReportNode.fromJson(Map<String, dynamic> json) {
    final children = json['children'];
    if (children is! List) {
      throw const FormatException('Invalid category children');
    }
    final direct = strictString(json, 'direct_amount');
    final aggregate = strictString(json, 'aggregate_amount');
    final percentage = strictString(json, 'percentage');
    parseMoneyMinorUnits(direct);
    parseMoneyMinorUnits(aggregate);
    double.parse(percentage);
    return CategoryReportNode(
      id: strictInt(json, 'category_id'),
      name: strictString(json, 'category_name'),
      directAmount: direct,
      aggregateAmount: aggregate,
      percentage: percentage,
      children: children
          .map(
            (e) => CategoryReportNode.fromJson(strictMap(e, 'category node')),
          )
          .toList(growable: false),
    );
  }
  final int id;
  final String name, directAmount, aggregateAmount, percentage;
  final List<CategoryReportNode> children;
}

class CategoryReport {
  const CategoryReport({
    required this.totalAmount,
    required this.transactionCount,
    required this.roots,
  });
  factory CategoryReport.fromJson(Map<String, dynamic> json) {
    final hierarchy = json['hierarchy'];
    if (hierarchy is! List || json['transaction_count'] is! int) {
      throw const FormatException('Invalid category report');
    }
    final total = strictString(json, 'total_amount');
    parseMoneyMinorUnits(total);
    return CategoryReport(
      totalAmount: total,
      transactionCount: json['transaction_count'] as int,
      roots: hierarchy
          .map(
            (e) => CategoryReportNode.fromJson(strictMap(e, 'category node')),
          )
          .toList(growable: false),
    );
  }
  final String totalAmount;
  final int transactionCount;
  final List<CategoryReportNode> roots;
}

class GoalReportItem {
  const GoalReportItem({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    required this.progressPercentage,
    required this.status,
    required this.planningStatus,
  });
  factory GoalReportItem.fromJson(Map<String, dynamic> json) {
    const statuses = {'IN_PROGRESS', 'COMPLETED', 'CANCELLED'};
    const planning = {
      'ON_TRACK',
      'TARGET_REACHED',
      'OVERDUE',
      'AT_RISK',
      'NOT_FEASIBLE',
      'COMPLETED',
      'CANCELLED',
    };
    final status = strictString(json, 'status');
    final plan = strictString(json, 'planning_status');
    if (!statuses.contains(status) || !planning.contains(plan)) {
      throw const FormatException('Invalid goal status');
    }
    final target = strictString(json, 'target_amount');
    final saved = strictString(json, 'saved_amount');
    final progress = strictString(json, 'progress_percentage');
    parseMoneyMinorUnits(target);
    parseMoneyMinorUnits(saved);
    double.parse(progress);
    return GoalReportItem(
      id: strictInt(json, 'goal_id'),
      name: strictString(json, 'name'),
      targetAmount: target,
      savedAmount: saved,
      progressPercentage: progress,
      status: status,
      planningStatus: plan,
    );
  }
  final int id;
  final String name,
      targetAmount,
      savedAmount,
      progressPercentage,
      status,
      planningStatus;
}

class SavingGoalsReport {
  const SavingGoalsReport(this.goals);
  factory SavingGoalsReport.fromJson(Map<String, dynamic> json) {
    final raw = json['goals'];
    if (raw is! List) throw const FormatException('Invalid goals report');
    return SavingGoalsReport(
      raw
          .map((e) => GoalReportItem.fromJson(strictMap(e, 'goal report item')))
          .toList(growable: false),
    );
  }
  final List<GoalReportItem> goals;
}
