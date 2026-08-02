import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';
import '../../domain/usecases/get_expense_totals_usecase.dart';
import '../providers/expense_provider.dart';
import '../widgets/period_selector.dart';
import '../widgets/summary_card.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalsAsync = ref.watch(periodTotalsProvider);
    final period      = ref.watch(selectedPeriodProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Summary')),
      body: Column(
        children: [
          const SizedBox(height: 4),
          const PeriodSelector(),
          const SizedBox(height: 12),
          Expanded(
            child: totalsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error:   (e, _) => Center(child: Text('Error: $e')),
              data:    (totals) => _SummaryBody(
                totals: totals,
                period: period,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryBody extends StatefulWidget {
  final ExpenseTotals totals;
  final RecurrencePeriod period;
  const _SummaryBody({required this.totals, required this.period});

  @override
  State<_SummaryBody> createState() => _SummaryBodyState();
}

class _SummaryBodyState extends State<_SummaryBody> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final theme    = Theme.of(context);
    final currency = NumberFormat.simpleCurrency();

    // Only categories that have spend.
    final entries = widget.totals.byCategory.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('No data for this period',
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      children: [
        // ── Total card ────────────────────────────────────────────
        SummaryCard(
          title:       'Total — ${widget.period.label}',
          total:       widget.totals.total,
          count:       entries.fold(0, (s, _) => s + 1),
          accentColor: AppColors.primary,
          icon:        Icons.account_balance_wallet_rounded,
        ),
        const SizedBox(height: 20),

        // ── Pie chart ─────────────────────────────────────────────
        Text('By Category', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              pieTouchData: PieTouchData(
                touchCallback: (_, response) {
                  setState(() {
                    if (response == null ||
                        response.touchedSection == null) {
                      _touchedIndex = null;
                    } else {
                      _touchedIndex = response
                          .touchedSection!.touchedSectionIndex;
                    }
                  });
                },
              ),
              sections: List.generate(entries.length, (i) {
                final cat     = entries[i].key;
                final amount  = entries[i].value;
                final pct     = widget.totals.total > 0
                    ? amount / widget.totals.total * 100
                    : 0.0;
                final touched = _touchedIndex == i;
                return PieChartSectionData(
                  color:  cat.color,
                  value:  amount,
                  radius: touched ? 72 : 60,
                  title:  touched
                      ? '${pct.toStringAsFixed(1)}%'
                      : '',
                  titleStyle: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize:   13,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // ── Bar chart ─────────────────────────────────────────────
        Text('Breakdown', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              maxY:      entries.first.value * 1.2,
              gridData:  const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles:   const AxisTitles(),
                topTitles:    const AxisTitles(),
                rightTitles:  const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      final i = value.toInt();
                      if (i >= entries.length) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Icon(
                          entries[i].key.icon,
                          size:  14,
                          color: entries[i].key.color,
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: List.generate(entries.length, (i) {
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY:   entries[i].value,
                      color: entries[i].key.color,
                      width: 18,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6)),
                    ),
                  ],
                );
              }),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, _, rod, __) {
                    final cat = entries[group.x].key;
                    return BarTooltipItem(
                      '${cat.label}\n',
                      TextStyle(
                          color:      Colors.white,
                          fontWeight: FontWeight.w700),
                      children: [
                        TextSpan(
                          text: currency.format(rod.toY),
                          style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w400),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ── Category rows ─────────────────────────────────────────
        Text('Detail', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        ...entries.map((entry) => _CategoryRow(
              category: entry.key,
              amount:   entry.value,
              total:    widget.totals.total,
            )),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final ExpenseCategory category;
  final double amount;
  final double total;

  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct      = total > 0 ? amount / total : 0.0;
    final currency = NumberFormat.simpleCurrency();
    final theme    = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width:  36,
                height: 36,
                decoration: BoxDecoration(
                  color:        category.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(category.icon, color: category.color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(category.label,
                            style: theme.textTheme.titleMedium),
                        Text(
                          currency.format(amount),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color:      category.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value:            pct,
                        minHeight:        6,
                        color:            category.color,
                        backgroundColor:  category.color.withOpacity(0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
