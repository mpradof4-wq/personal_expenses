import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/enums/expense_category.dart';
import '../../domain/entities/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/category_icon_label.dart';
import '../widgets/expense_card.dart';
import '../widgets/period_selector.dart';
import '../widgets/summary_card.dart';
import 'add_edit_expense_screen.dart';
import 'expense_list_screen.dart';
import 'summary_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  static const _tabs = [
    _DashboardTab(),
    ExpenseListScreen(),
    SummaryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon:         Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label:        'Dashboard',
          ),
          NavigationDestination(
            icon:         Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label:        'Expenses',
          ),
          NavigationDestination(
            icon:         Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label:        'Summary',
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dashboard tab (inline — avoids a separate file for a small widget tree)
// ─────────────────────────────────────────────────────────────────────────────
class _DashboardTab extends ConsumerWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalsAsync  = ref.watch(periodTotalsProvider);
    final listAsync    = ref.watch(expenseListProvider);
    final period       = ref.watch(selectedPeriodProvider);
    final theme        = Theme.of(context);
    final currency     = NumberFormat.simpleCurrency();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Expenses'),
        actions: [
          IconButton(
            icon:    const Icon(Icons.add_circle_rounded,
                color: AppColors.primary, size: 28),
            tooltip: 'Add expense',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => const AddEditExpenseScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(expenseListProvider),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            const SizedBox(height: 8),

            // Period selector
            const PeriodSelector(),
            const SizedBox(height: 20),

            // Total card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: totalsAsync.when(
                loading: () => const _TotalShimmer(),
                error:   (e, _) => Text('Error: $e'),
                data: (totals) => _TotalHero(
                  total:    totals.total,
                  period:   period.label,
                  currency: currency,
                  theme:    theme,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Top categories
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Top Categories', style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 12),
            totalsAsync.when(
              loading: () => const SizedBox(height: 80),
              error:   (_, __) => const SizedBox(),
              data: (totals) {
                final top = totals.byCategory.entries
                    .where((e) => e.value > 0)
                    .toList()
                  ..sort((a, b) => b.value.compareTo(a.value));
                final shown = top.take(5).toList();
                if (shown.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('No expenses this period',
                        style: TextStyle(color: Colors.grey)),
                  );
                }
                return SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount:    shown.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _TopCategoryCard(
                      category: shown[i].key,
                      amount:   shown[i].value,
                      total:    totals.total,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Recent expenses
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent', style: theme.textTheme.titleLarge),
                ],
              ),
            ),
            const SizedBox(height: 8),
            listAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error:   (e, _) => Center(child: Text('Error: $e')),
              data: (expenses) {
                final recent = expenses.take(5).toList();
                if (recent.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('No expenses this period',
                          style: TextStyle(color: Colors.grey)),
                    ),
                  );
                }
                return Column(
                  children: recent
                      .map((e) => ExpenseCard(
                            expense: e,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddEditExpenseScreen(expense: e),
                              ),
                            ),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalHero extends StatelessWidget {
  final double total;
  final String period;
  final NumberFormat currency;
  final ThemeData theme;
  const _TotalHero({
    required this.total,
    required this.period,
    required this.currency,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF7B9FF5)],
          begin:  Alignment.topLeft,
          end:    Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$period Total',
            style: const TextStyle(
                color: Colors.white70, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            currency.format(total),
            style: const TextStyle(
              color:      Colors.white,
              fontSize:   36,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalShimmer extends StatelessWidget {
  const _TotalShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color:        Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _TopCategoryCard extends StatelessWidget {
  final ExpenseCategory category;
  final double amount;
  final double total;

  const _TopCategoryCard({
    required this.category,
    required this.amount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? amount / total : 0.0;
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:        category.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: category.color.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:  MainAxisAlignment.spaceBetween,
        children: [
          Icon(category.icon, color: category.color, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${(pct * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  color:      category.color,
                  fontWeight: FontWeight.w700,
                  fontSize:   15,
                ),
              ),
              Text(
                category.label,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
