import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/home_providers.dart';
import '../../pantry/providers/pantry_providers.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${user?.displayName ?? 'Chef'}!',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      'Here is your pantry overview',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    // Sign out
                    ref.read(authControllerProvider.notifier).signOut();
                  },
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Spending & Budget Card
            _buildBudgetCard(context, ref),

            const SizedBox(height: 32),

            // Expiring Soon Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Expiring Soon',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildExpiringList(context, ref),

            const SizedBox(height: 32),

            // Waste Tracker Section
            Text(
              'Waste Tracker',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildWasteTracker(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, WidgetRef ref) {
    final totalSpend = ref.watch(currentMonthTotalSpendProvider);
    final user = ref.watch(authStateProvider).value;
    final budget = user?.monthlyBudget ?? 500.0;

    final progress = budget > 0 ? (totalSpend / budget).clamp(0.0, 1.0) : 0.0;
    final remaining = budget - totalSpend;

    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Spend',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${totalSpend.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Budget: \$${budget.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: const Color(0xFFE0E0E0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              remaining >= 0
                  ? 'You have \$${remaining.toStringAsFixed(2)} remaining for the month'
                  : 'You are \$${remaining.abs().toStringAsFixed(2)} over budget',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: remaining >= 0
                    ? AppColors.textSecondaryLight
                    : AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpiringList(BuildContext context, WidgetRef ref) {
    final pantryAsync = ref.watch(pantryItemsProvider);

    return SizedBox(
      height: 140,
      child: pantryAsync.when(
        data: (items) {
          final expiringItems =
              items
                  .where(
                    (i) => i.daysUntilExpiry <= 7 && i.daysUntilExpiry >= 0,
                  )
                  .toList()
                ..sort(
                  (a, b) => a.daysUntilExpiry.compareTo(b.daysUntilExpiry),
                );

          if (expiringItems.isEmpty) {
            return const Center(
              child: Text(
                'No items expiring soon!',
                style: TextStyle(color: AppColors.textSecondaryLight),
              ),
            );
          }

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: expiringItems.length,
            itemBuilder: (context, index) {
              final item = expiringItems[index];
              final days = item.daysUntilExpiry;
              final color = days <= 2
                  ? AppColors.expireCritical
                  : AppColors.expireWarning;

              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.5)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fastfood, size: 32, color: color),
                    const SizedBox(height: 12),
                    Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (days == 0 && item.expiryDate != null)
                      _ExpirationCountdown(
                        expiryDate: item.expiryDate!,
                        color: color,
                      )
                    else
                      Text(
                        'in $days ${days == 1 ? 'day' : 'days'}',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => const Center(child: Text('Error loading pantry')),
      ),
    );
  }

  Widget _buildWasteTracker(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(currentMonthExpensesProvider);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: expensesAsync.when(
          data: (expenses) {
            // Calculate total spend by weekday for the current week
            // Note: In a full app, we would strictly filter for `date` in the current week.
            // For now, we'll map all expenses in the month to their weekdays to show data.
            final Map<int, double> spendByDay = {
              1: 0,
              2: 0,
              3: 0,
              4: 0,
              5: 0,
              6: 0,
              7: 0,
            };
            for (final e in expenses) {
              spendByDay[e.date.weekday] =
                  (spendByDay[e.date.weekday] ?? 0) + e.amount;
            }

            final maxSpend = spendByDay.values.fold(
              0.0,
              (a, b) => a > b ? a : b,
            );
            final maxY = maxSpend > 0
                ? ((maxSpend / 10).ceil() * 10).toDouble()
                : 20.0;

            return SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          const style = TextStyle(
                            color: AppColors.textSecondaryLight,
                            fontSize: 10,
                          );
                          Widget text;
                          switch (value.toInt()) {
                            case 0:
                              text = const Text('Mon', style: style);
                              break;
                            case 1:
                              text = const Text('Tue', style: style);
                              break;
                            case 2:
                              text = const Text('Wed', style: style);
                              break;
                            case 3:
                              text = const Text('Thu', style: style);
                              break;
                            case 4:
                              text = const Text('Fri', style: style);
                              break;
                            case 5:
                              text = const Text('Sat', style: style);
                              break;
                            case 6:
                              text = const Text('Sun', style: style);
                              break;
                            default:
                              text = const Text('', style: style);
                              break;
                          }
                          return SideTitleWidget(
                            meta: meta,
                            space: 4,
                            child: text,
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: spendByDay[1]!,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: spendByDay[2]!,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 2,
                      barRods: [
                        BarChartRodData(
                          toY: spendByDay[3]!,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 3,
                      barRods: [
                        BarChartRodData(
                          toY: spendByDay[4]!,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 4,
                      barRods: [
                        BarChartRodData(
                          toY: spendByDay[5]!,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 5,
                      barRods: [
                        BarChartRodData(
                          toY: spendByDay[6]!,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 6,
                      barRods: [
                        BarChartRodData(
                          toY: spendByDay[7]!,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, st) => const SizedBox(
            height: 200,
            child: Center(child: Text('Error loading tracker')),
          ),
        ),
      ),
    );
  }
}

class _ExpirationCountdown extends StatefulWidget {
  final DateTime expiryDate;
  final Color color;

  const _ExpirationCountdown({required this.expiryDate, required this.color});

  @override
  State<_ExpirationCountdown> createState() => _ExpirationCountdownState();
}

class _ExpirationCountdownState extends State<_ExpirationCountdown> {
  late DateTime _targetTime;

  @override
  void initState() {
    super.initState();
    _targetTime = DateTime(
      widget.expiryDate.year,
      widget.expiryDate.month,
      widget.expiryDate.day,
      23,
      59,
      59,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final now = DateTime.now();
        final diff = _targetTime.difference(now);

        if (diff.isNegative) {
          return Text(
            'Expired!',
            style: TextStyle(
              color: widget.color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          );
        }

        final hours = diff.inHours.toString().padLeft(2, '0');
        final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
        final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');

        return Text(
          '$hours:$minutes:$seconds',
          style: TextStyle(
            color: widget.color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
      },
    );
  }
}
