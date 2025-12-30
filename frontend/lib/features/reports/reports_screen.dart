import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/carbon_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';
import '../../core/constants.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.id;

    if (userId != null) {
      await Future.wait([
        context.read<CarbonProvider>().loadCategoryBreakdown(userId),
        context.read<CarbonProvider>().loadMonthlyHistory(userId),
        context.read<CarbonProvider>().loadCarbonReports(userId),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports Carbone'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: Consumer<CarbonProvider>(
          builder: (context, carbonProvider, child) {
            if (carbonProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Breakdown Chart
                  const Text(
                    'Répartition par catégorie',
                    style: AppTheme.heading3,
                  ),
                  const SizedBox(height: 16),
                  if (carbonProvider.categoryBreakdown.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text('Aucune donnée disponible'),
                        ),
                      ),
                    )
                  else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          height: 250,
                          child: PieChart(
                            PieChartData(
                              sections: _buildPieChartSections(
                                  carbonProvider.categoryBreakdown),
                              sectionsSpace: 2,
                              centerSpaceRadius: 50,
                              borderData: FlBorderData(show: false),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Category List
                    ...carbonProvider.categoryBreakdown.map((breakdown) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppTheme.primaryGreen.withValues(alpha: 0.1),
                            child: Text(
                              AppConstants.categoryIcons[breakdown.category] ??
                                  '📦',
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          title: Text(
                            AppConstants.categoryNames[breakdown.category] ??
                                breakdown.category,
                            style: AppTheme.bodyLarge,
                          ),
                          subtitle: Text(
                            '${breakdown.transactionCount} transaction${breakdown.transactionCount > 1 ? 's' : ''}',
                            style: AppTheme.bodySmall,
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                FormatUtils.formatCarbon(
                                    breakdown.totalCarbon),
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                              Text(
                                '${breakdown.percentage.toStringAsFixed(1)}%',
                                style: AppTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 24),

                  // Monthly History Chart
                  const Text(
                    'Historique mensuel',
                    style: AppTheme.heading3,
                  ),
                  const SizedBox(height: 16),
                  if (carbonProvider.monthlyHistory.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text('Aucune donnée disponible'),
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          height: 250,
                          child: LineChart(
                            LineChartData(
                              gridData: const FlGridData(
                                show: true,
                                drawVerticalLine: true,
                                horizontalInterval: 20,
                                verticalInterval: 1,
                              ),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 50,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        '${value.toInt()}kg',
                                        style: AppTheme.bodySmall,
                                      );
                                    },
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 30,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      final months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
                                      final now = DateTime.now();
                                      final monthIndex = (now.month - 12 + value.toInt()) % 12;
                                      if (value.toInt() >= 0 && value.toInt() < carbonProvider.monthlyHistory.length) {
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 8.0),
                                          child: Text(
                                            months[monthIndex],
                                            style: AppTheme.bodySmall,
                                          ),
                                        );
                                      }
                                      return const SizedBox();
                                    },
                                  ),
                                ),
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              borderData: FlBorderData(
                                show: true,
                                border: Border.all(
                                  color: Colors.grey.withValues(alpha: 0.2),
                                ),
                              ),
                              minX: 0,
                              maxX: (carbonProvider.monthlyHistory.length - 1).toDouble(),
                              minY: 0,
                              lineBarsData: [
                                LineChartBarData(
                                  spots: carbonProvider.monthlyHistory
                                      .asMap()
                                      .entries
                                      .map((entry) => FlSpot(
                                          entry.key.toDouble(), entry.value))
                                      .toList(),
                                  isCurved: true,
                                  color: AppTheme.primaryGreen,
                                  barWidth: 3,
                                  dotData: const FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: AppTheme.primaryGreen
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Generated Reports
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Rapports générés',
                        style: AppTheme.heading3,
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _generateReport(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Générer'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (carbonProvider.reports.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text('Aucun rapport disponible'),
                        ),
                      ),
                    )
                  else
                    ...carbonProvider.reports.map((report) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.primaryGreen,
                            child: Icon(
                              Icons.description,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            FormatUtils.formatMonthYear(
                                report.year, report.month),
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${report.transactionCount} transactions • ${FormatUtils.formatCarbon(report.totalCarbon)}',
                            style: AppTheme.bodySmall,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showReportDetails(context, report),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(List breakdown) {
    final colors = [
      AppTheme.primaryGreen,
      AppTheme.lightGreen,
      AppTheme.accentGreen,
      AppTheme.mediumImpact,
      AppTheme.lowImpact,
      Colors.blue,
      Colors.purple,
      Colors.orange,
    ];

    return breakdown.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      return PieChartSectionData(
        value: item.totalCarbon,
        title: '${item.percentage.toStringAsFixed(0)}%',
        color: colors[index % colors.length],
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Future<void> _generateReport(BuildContext context) async {
    final now = DateTime.now();
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.id;

    if (userId == null) return;

    final carbonProvider = context.read<CarbonProvider>();
    final report =
        await carbonProvider.generateMonthlyReport(userId, now.year, now.month);

    if (!context.mounted) return;

    if (report != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rapport généré avec succès'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
    } else if (carbonProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(carbonProvider.errorMessage!),
          backgroundColor: AppTheme.highImpact,
        ),
      );
    }
  }

  void _showReportDetails(BuildContext context, report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          FormatUtils.formatMonthYear(report.year, report.month),
          style: AppTheme.heading3,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Stats
              Card(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildStatRow(
                        'Total Carbone',
                        FormatUtils.formatCarbon(report.totalCarbon),
                        Icons.eco,
                      ),
                      const Divider(height: 16),
                      _buildStatRow(
                        'Total Montant',
                        FormatUtils.formatCurrency(report.totalAmount, 'EUR'),
                        Icons.euro,
                      ),
                      const Divider(height: 16),
                      _buildStatRow(
                        'Transactions',
                        '${report.transactionCount}',
                        Icons.receipt,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Top Categories
              if (report.topCategories.isNotEmpty) ...[
                Text(
                  'Catégories principales',
                  style: AppTheme.heading3.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 8),
                ...report.topCategories.take(5).map((cat) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                        child: Text(
                          AppConstants.categoryIcons[cat.category] ?? '📦',
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      title: Text(
                        AppConstants.categoryNames[cat.category] ?? cat.category,
                        style: AppTheme.bodyMedium,
                      ),
                      subtitle: Text(
                        FormatUtils.formatCurrency(cat.amount, 'EUR'),
                        style: AppTheme.bodySmall,
                      ),
                      trailing: Text(
                        FormatUtils.formatCarbon(cat.carbon),
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ],
              
              // Recommendations
              if (report.recommendations != null && report.recommendations!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Recommandations',
                  style: AppTheme.heading3.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Card(
                  color: AppTheme.accentGreen.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      report.recommendations ?? '',
                      style: AppTheme.bodyMedium,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryGreen, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: AppTheme.bodyMedium),
        ),
        Text(
          value,
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryGreen,
          ),
        ),
      ],
    );
  }
}
