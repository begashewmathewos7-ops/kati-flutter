import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/transaction_model.dart';
import '../../services/auth_provider.dart';
import '../../widgets/kati_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/transaction_tile.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  int _touchedPieIndex = -1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await auth.apiService.getPaymentHistory(limit: 10);

    if (response.success && response.data != null) {
      final List<dynamic> txList = response.data!['transactions'] ?? [];
      setState(() {
        _transactions =
            txList.map((t) => TransactionModel.fromJson(t)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KatiColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Dashboard',
                    style: TextStyle(
                      color: KatiColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(Icons.tune_rounded, color: KatiColors.textMuted),
                ],
              ),
              const SizedBox(height: 24),

              // Stat Cards
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Total Revenue',
                      value: '\$12,450',
                      icon: Icons.trending_up_rounded,
                      iconColor: KatiColors.success,
                      changePercent: 12.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Transactions',
                      value: '148',
                      icon: Icons.receipt_long_rounded,
                      iconColor: KatiColors.primary,
                      changePercent: 8.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Active Links',
                      value: '23',
                      icon: Icons.link_rounded,
                      iconColor: KatiColors.info,
                      changePercent: 3.1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Success Rate',
                      value: '94.2%',
                      icon: Icons.verified_rounded,
                      iconColor: KatiColors.accent,
                      changePercent: 1.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Efficiency Chart (Pie chart like in Z Pay)
              const Text(
                'Efficiency',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              KatiCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    response == null ||
                                    response.touchedSection == null) {
                                  _touchedPieIndex = -1;
                                  return;
                                }
                                _touchedPieIndex = response
                                    .touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          borderData: FlBorderData(show: false),
                          sectionsSpace: 3,
                          centerSpaceRadius: 50,
                          sections: _buildPieSections(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ChartLegend(
                          color: KatiColors.chartPurple,
                          label: 'Completed',
                          value: '65%',
                        ),
                        _ChartLegend(
                          color: KatiColors.chartGreen,
                          label: 'Pending',
                          value: '20%',
                        ),
                        _ChartLegend(
                          color: KatiColors.chartBlue,
                          label: 'Failed',
                          value: '15%',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Revenue Chart (Bar chart)
              const Text(
                'Revenue Overview',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              KatiCard(
                child: SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 6000,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => KatiColors.cardDark,
                          tooltipRoundedRadius: 8,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '\$${rod.toY.toInt()}',
                              const TextStyle(
                                color: KatiColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const days = [
                                'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
                              ];
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  days[value.toInt()],
                                  style: const TextStyle(
                                    color: KatiColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      barGroups: [
                        _makeBarGroup(0, 3200),
                        _makeBarGroup(1, 4100),
                        _makeBarGroup(2, 2800),
                        _makeBarGroup(3, 5200),
                        _makeBarGroup(4, 3800),
                        _makeBarGroup(5, 4500),
                        _makeBarGroup(6, 2100),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(
                      color: KatiColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'View All',
                      style: TextStyle(color: KatiColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTransactionsList(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    return [
      PieChartSectionData(
        color: KatiColors.chartPurple,
        value: 65,
        title: _touchedPieIndex == 0 ? '65%' : '',
        radius: _touchedPieIndex == 0 ? 35 : 28,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      PieChartSectionData(
        color: KatiColors.chartGreen,
        value: 20,
        title: _touchedPieIndex == 1 ? '20%' : '',
        radius: _touchedPieIndex == 1 ? 35 : 28,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      PieChartSectionData(
        color: KatiColors.chartBlue,
        value: 15,
        title: _touchedPieIndex == 2 ? '15%' : '',
        radius: _touchedPieIndex == 2 ? 35 : 28,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    ];
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: const LinearGradient(
            colors: [KatiColors.primary, KatiColors.primaryLight],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          width: 20,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: KatiColors.primary),
        ),
      );
    }

    if (_transactions.isEmpty) {
      // Show demo transactions when no API data
      final demoTransactions = [
        _DemoTransaction('Freelance Design', 2500, 'success', DateTime.now().subtract(const Duration(hours: 2))),
        _DemoTransaction('Website Development', 5000, 'success', DateTime.now().subtract(const Duration(hours: 5))),
        _DemoTransaction('Logo Package', 1200, 'pending', DateTime.now().subtract(const Duration(hours: 8))),
        _DemoTransaction('Consultation Fee', 800, 'success', DateTime.now().subtract(const Duration(days: 1))),
        _DemoTransaction('Mobile App Design', 3500, 'failed', DateTime.now().subtract(const Duration(days: 2))),
      ];

      return KatiCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: demoTransactions.map((tx) {
            return _DemoTransactionTile(transaction: tx);
          }).toList(),
        ),
      );
    }

    return KatiCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: _transactions.map((tx) {
          return TransactionTile(transaction: tx);
        }).toList(),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _ChartLegend({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label $value',
          style: const TextStyle(
            color: KatiColors.textMuted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _DemoTransaction {
  final String description;
  final double amount;
  final String status;
  final DateTime date;

  _DemoTransaction(this.description, this.amount, this.status, this.date);
}

class _DemoTransactionTile extends StatelessWidget {
  final _DemoTransaction transaction;

  const _DemoTransactionTile({required this.transaction});

  Color get _statusColor {
    switch (transaction.status) {
      case 'success':
        return KatiColors.success;
      case 'pending':
        return KatiColors.warning;
      case 'failed':
        return KatiColors.error;
      default:
        return KatiColors.textMuted;
    }
  }

  IconData get _statusIcon {
    switch (transaction.status) {
      case 'success':
        return Icons.check_circle;
      case 'pending':
        return Icons.access_time;
      case 'failed':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _statusColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(_statusIcon, color: _statusColor, size: 22),
      ),
      title: Text(
        transaction.description,
        style: const TextStyle(
          color: KatiColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        DateFormat('MMM d, yyyy - HH:mm').format(transaction.date),
        style: const TextStyle(
          color: KatiColors.textMuted,
          fontSize: 12,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${transaction.amount.toStringAsFixed(2)} ETB',
            style: const TextStyle(
              color: KatiColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            transaction.status.toUpperCase(),
            style: TextStyle(
              color: _statusColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
