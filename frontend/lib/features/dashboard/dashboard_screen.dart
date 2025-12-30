import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/carbon_provider.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/providers/categories_provider.dart';
import '../../core/utils/format_utils.dart';
import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';
import '../transactions/create_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onNavigateToTab;
  
  const DashboardScreen({super.key, this.onNavigateToTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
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
        context.read<CarbonProvider>().loadCarbonStats(userId),
        context.read<TransactionProvider>().loadTransactions(userId),
        context.read<CategoriesProvider>().loadCategories(),
      ]);
    }
  }

  Future<void> _handleRefresh() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _handleRefresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: Consumer2<CarbonProvider, TransactionProvider>(
          builder: (context, carbonProvider, transactionProvider, child) {
            if (carbonProvider.isLoading || transactionProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final stats = carbonProvider.carbonStats;
            final recentTransactions = transactionProvider.transactions.take(5).toList();

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Message
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return Text(
                        'Bonjour, ${authProvider.user?.firstName ?? ""}',
                        style: AppTheme.heading2,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Voici votre empreinte carbone',
                    style: AppTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  // Carbon Statistics Cards
                  if (stats != null) ...[
                    // Eco Score Card
                    _buildEcoScoreCard(stats),
                    const SizedBox(height: 16),

                    // Monthly Carbon Card
                    _buildMonthlyCarbonCard(stats),
                    const SizedBox(height: 16),

                    // Budget Progress Card
                    _buildBudgetProgressCard(stats),
                    const SizedBox(height: 24),
                  ],

                  // Quick Actions
                  const Text(
                    'Actions rapides',
                    style: AppTheme.heading3,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionButton(
                          icon: Icons.add,
                          label: 'Nouvelle transaction',
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const CreateTransactionScreen(),
                              ),
                            );
                            if (result == true) {
                              _handleRefresh();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickActionButton(
                          icon: Icons.bar_chart,
                          label: 'Rapports',
                          onTap: () {
                            // Navigate to reports tab (index 2)
                            widget.onNavigateToTab?.call(2);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Recent Transactions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Transactions récentes',
                        style: AppTheme.heading3,
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to all transactions
                        },
                        child: const Text('Voir tout'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (recentTransactions.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text(
                            'Aucune transaction',
                            style: AppTheme.bodyMedium,
                          ),
                        ),
                      ),
                    )
                  else
                    ...recentTransactions.map((transaction) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppTheme.primaryGreen.withValues(alpha: 0.1),
                            child: Text(
                              AppConstants.categoryIcons[transaction.category] ??
                                  '💳',
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          title: Text(
                            transaction.merchantName ?? 'Transaction',
                            style: AppTheme.bodyLarge,
                          ),
                          subtitle: Text(
                            '${FormatUtils.formatDate(transaction.date)} • ${AppConstants.categoryNames[transaction.category] ?? transaction.category}',
                            style: AppTheme.bodySmall,
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                FormatUtils.formatCurrency(
                                    transaction.amount, transaction.currency),
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                FormatUtils.formatCarbon(
                                    transaction.carbonFootprint),
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.mediumImpact,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'dashboard_fab',
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateTransactionScreen(),
            ),
          );
          if (result == true) {
            _handleRefresh();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEcoScoreCard(stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              'Éco-Score',
              style: AppTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text(
              '${stats.ecoScore}',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppTheme.getEcoScoreColor(stats.ecoScore),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              stats.budgetStatus,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.getEcoScoreColor(stats.ecoScore),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyCarbonCard(stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.eco,
                color: AppTheme.primaryGreen,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Carbone ce mois',
                    style: AppTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    FormatUtils.formatCarbon(stats.monthlyCarbon),
                    style: AppTheme.heading2.copyWith(
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetProgressCard(stats) {
    final percentage = stats.carbonPercentage.clamp(0.0, 100.0) / 100;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Budget carbone',
                  style: AppTheme.bodyMedium,
                ),
                Text(
                  FormatUtils.formatPercentage(stats.carbonPercentage),
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getCarbonColor(
                        stats.monthlyCarbon, stats.carbonBudget),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 12,
                backgroundColor: AppTheme.divider,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.getCarbonColor(
                      stats.monthlyCarbon, stats.carbonBudget),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  FormatUtils.formatCarbon(stats.monthlyCarbon),
                  style: AppTheme.bodySmall,
                ),
                Text(
                  'sur ${FormatUtils.formatCarbon(stats.carbonBudget)}',
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.primaryGreen, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
