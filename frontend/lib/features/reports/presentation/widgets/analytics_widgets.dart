import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../data/models/report_models.dart';

class ReportPeriodSelector extends StatelessWidget {
  const ReportPeriodSelector({
    required this.period,
    required this.onKind,
    required this.onMove,
    super.key,
  });
  final ReportPeriod period;
  final ValueChanged<ReportPeriodKind> onKind;
  final ValueChanged<int> onMove;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: FinMateColors.lighterBlue,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: ReportPeriodKind.values
              .map((kind) {
                return Expanded(
                  child: Semantics(
                    selected: kind == period.kind,
                    button: true,
                    child: InkWell(
                      key: Key('period-${kind.name}'),
                      onTap: () => onKind(kind),
                      borderRadius: BorderRadius.circular(18),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: kind == period.kind
                              ? FinMateColors.babyBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: FittedBox(
                          child: Text(
                            _kindLabel(kind),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          IconButton(
            key: const Key('previous-period'),
            onPressed: () => onMove(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              _rangeLabel(period),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          IconButton(
            key: const Key('next-period'),
            onPressed: () => onMove(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ],
  );
}

String _kindLabel(ReportPeriodKind value) => switch (value) {
  ReportPeriodKind.daily => 'Daily',
  ReportPeriodKind.weekly => 'Weekly',
  ReportPeriodKind.monthly => 'Monthly',
  ReportPeriodKind.yearly => 'Yearly',
};
String _rangeLabel(ReportPeriod period) {
  final format = DateFormat('dd MMM yyyy');
  return period.from == period.to
      ? format.format(period.from)
      : '${format.format(period.from)} – ${format.format(period.to)}';
}

class FinancialOverviewCard extends StatelessWidget {
  const FinancialOverviewCard({required this.overview, super.key});
  final OverviewReport overview;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 15),
    decoration: BoxDecoration(
      color: const Color(0xFF154AAF),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TOTAL BALANCE',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          FinMateFormatters.money(overview.totalCurrentBalance),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _smallMetric('Available', overview.totalAvailableBalance),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _smallMetric('Reserved', overview.totalReservedBalance),
            ),
          ],
        ),
      ],
    ),
  );
  Widget _smallMetric(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          FinMateFormatters.money(value),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}

class CashFlowSummary extends StatelessWidget {
  const CashFlowSummary({required this.report, super.key});
  final CashFlowReport report;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      _SummaryTile(
        label: 'Income',
        value: report.totalIncome,
        icon: Icons.north_east,
        color: FinMateColors.primaryBlue,
      ),
      _SummaryTile(
        label: 'Expense',
        value: report.totalExpense,
        icon: Icons.south_east,
        color: FinMateColors.oceanBlue,
      ),
      _SummaryTile(
        label: 'Net Cash Flow',
        value: report.netCashFlow,
        icon: Icons.swap_vert,
        color: FinMateColors.textPrimary,
      ),
    ],
  );
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: (MediaQuery.sizeOf(context).width - 66) / 2,
    constraints: const BoxConstraints(minWidth: 145, maxWidth: 260),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            FinMateFormatters.money(value),
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class IncomeExpenseChart extends StatefulWidget {
  const IncomeExpenseChart({required this.points, super.key});
  final List<CashFlowPoint> points;

  @override
  State<IncomeExpenseChart> createState() => _IncomeExpenseChartState();
}

class _IncomeExpenseChartState extends State<IncomeExpenseChart> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _revealLatestDataBucket();
  }

  @override
  void didUpdateWidget(covariant IncomeExpenseChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) {
      _revealLatestDataBucket();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _revealLatestDataBucket() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients || widget.points.isEmpty) {
        return;
      }
      final index = widget.points.lastIndexWhere(
        (point) =>
            parseMoneyMinorUnits(point.income) != BigInt.zero ||
            parseMoneyMinorUnits(point.expense) != BigInt.zero,
      );
      if (index < 0) return;
      final position = _scrollController.position;
      final contentWidth = math.max(
        MediaQuery.sizeOf(context).width - 92,
        widget.points.length * 38.0,
      );
      final bucketCenter = contentWidth / widget.points.length * (index + .5);
      final target = (bucketCenter - position.viewportDimension / 2).clamp(
        0.0,
        position.maxScrollExtent,
      );
      if ((position.pixels - target).abs() > .5) {
        position.jumpTo(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) {
      return const ReportEmpty(
        message: 'No cash-flow buckets are available for this period.',
      );
    }
    final width = math.max(
      MediaQuery.sizeOf(context).width - 92,
      widget.points.length * 38.0,
    );
    return Semantics(
      label: widget.points
          .map(
            (p) =>
                '${p.period}: income ${FinMateFormatters.money(p.income)}, expense ${FinMateFormatters.money(p.expense)}',
          )
          .join('; '),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 12, 12),
        decoration: BoxDecoration(
          color: FinMateColors.lighterBlue,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Income & Expenses',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              key: const Key('cash-flow-chart-scroll'),
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: CustomPaint(
                size: Size(width, 190),
                painter: IncomeExpenseChartPainter(widget.points),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: FinMateColors.babyBlue, label: 'Income'),
                SizedBox(width: 20),
                _LegendDot(color: FinMateColors.oceanBlue, label: 'Expense'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class IncomeExpenseChartPainter extends CustomPainter {
  IncomeExpenseChartPainter(this.points);
  final List<CashFlowPoint> points;
  @override
  void paint(Canvas canvas, Size size) {
    final values = points.expand(
      (p) => [
        parseMoneyMinorUnits(p.income).abs(),
        parseMoneyMinorUnits(p.expense).abs(),
      ],
    );
    final maxValue = values.fold<BigInt>(BigInt.zero, (a, b) => a > b ? a : b);
    const top = 8.0, bottom = 28.0;
    final graphHeight = size.height - top - bottom;
    final slot = size.width / points.length;
    final grid = Paint()
      ..color = FinMateColors.babyBlue.withValues(alpha: .45)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + graphHeight * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final incomePaint = Paint()..color = FinMateColors.babyBlue;
    final expensePaint = Paint()..color = FinMateColors.oceanBlue;
    for (var i = 0; i < points.length; i++) {
      final income = parseMoneyMinorUnits(points[i].income).abs();
      final expense = parseMoneyMinorUnits(points[i].expense).abs();
      double height(BigInt value) => maxValue == BigInt.zero
          ? 0
          : graphHeight * (value.toDouble() / maxValue.toDouble());
      final center = slot * i + slot / 2;
      final barWidth = math.min(8.0, slot * .24);
      final ih = height(income), eh = height(expense);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            center - barWidth - 2,
            top + graphHeight - ih,
            barWidth,
            ih,
          ),
          const Radius.circular(3),
        ),
        incomePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(center + 2, top + graphHeight - eh, barWidth, eh),
          const Radius.circular(3),
        ),
        expensePaint,
      );
      final label = TextPainter(
        text: TextSpan(
          text: _bucketLabel(points[i].period),
          style: const TextStyle(
            color: FinMateColors.textPrimary,
            fontSize: 10,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: math.max(26, slot - 2));
      label.paint(
        canvas,
        Offset(center - label.width / 2, size.height - bottom + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant IncomeExpenseChartPainter oldDelegate) =>
      oldDelegate.points != points;
}

String _bucketLabel(String value) {
  final parts = value.split('-');
  if (parts.length == 3) {
    return parts[2];
  }
  if (parts.length == 2) {
    return DateFormat.MMM().format(
      DateTime(int.parse(parts[0]), int.parse(parts[1])),
    );
  }
  return value;
}

class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({required this.report, super.key});
  final CategoryReport report;
  @override
  Widget build(BuildContext context) {
    final roots = report.roots
        .where((e) => parseMoneyMinorUnits(e.aggregateAmount) != BigInt.zero)
        .toList();
    if (roots.isEmpty) {
      return const ReportEmpty(
        message: 'No expense categories in this period.',
      );
    }
    return Column(
      children: roots
          .map(
            (node) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          node.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Text(
                        FinMateFormatters.money(node.aggregateAmount),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (double.parse(node.percentage) / 100).clamp(0, 1),
                      minHeight: 9,
                      backgroundColor: FinMateColors.lighterBlue,
                      color: FinMateColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${node.percentage}% · ${node.children.length} subcategories',
                    style: const TextStyle(
                      color: FinMateColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class GoalProgressSection extends StatelessWidget {
  const GoalProgressSection({
    required this.report,
    required this.onGoal,
    super.key,
  });
  final SavingGoalsReport report;
  final ValueChanged<int> onGoal;
  @override
  Widget build(BuildContext context) {
    if (report.goals.isEmpty) {
      return const ReportEmpty(message: 'No saving goals yet.');
    }
    return Column(
      children: report.goals
          .take(5)
          .map((goal) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: FinMateColors.lighterBlue,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onGoal(goal.id),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.savings_outlined, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                goal.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              goal.planningStatus.replaceAll('_', ' '),
                              style: const TextStyle(
                                fontSize: 10,
                                color: FinMateColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: (double.parse(goal.progressPercentage) / 100)
                              .clamp(0, 1),
                          minHeight: 9,
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: Colors.white,
                          color: FinMateColors.success,
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${FinMateFormatters.money(goal.savedAmount)} saved',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            Text(
                              '${goal.progressPercentage}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Target ${FinMateFormatters.money(goal.targetAmount)}',
                          style: const TextStyle(
                            color: FinMateColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class ReportEmpty extends StatelessWidget {
  const ReportEmpty({required this.message, super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 22),
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: FinMateColors.textMuted),
      ),
    ),
  );
}

class ReportError extends StatelessWidget {
  const ReportError({required this.onRetry, super.key});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Column(
      children: [
        const Text(
          'Unable to load this section.',
          style: TextStyle(color: FinMateColors.error),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}

class SectionCard extends StatelessWidget {
  const SectionCard({required this.title, required this.child, super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 10),
      child,
    ],
  );
}
