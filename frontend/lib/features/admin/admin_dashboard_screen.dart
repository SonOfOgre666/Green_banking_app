import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/theme/app_theme.dart';
import 'users_screen.dart';
import 'transactions_screen.dart';
import 'emission_factors_screen.dart';
import 'merchant_rules_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAdminData();
    });
  }

  Future<void> _loadAdminData() async {
    final adminProvider = context.read<AdminProvider>();
    await Future.wait([
      adminProvider.loadAllUsers(),
      adminProvider.loadAllTransactions(),
      adminProvider.loadEmissionFactors(),
      adminProvider.loadMerchantRules(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        backgroundColor: AppTheme.primaryGreen,
      ),
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, child) {
          if (adminProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Utilisateurs',
                        adminProvider.users.length.toString(),
                        Icons.people,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Transactions',
                        adminProvider.allTransactions.length.toString(),
                        Icons.receipt,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Facteurs d\'émission',
                        adminProvider.emissionFactors.length.toString(),
                        Icons.eco,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Règles marchands',
                        adminProvider.merchantRules.length.toString(),
                        Icons.store,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Admin Actions
                const Text(
                  'Actions administratives',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                _buildActionCard(
                  'Gestion des utilisateurs',
                  'Voir et gérer tous les utilisateurs',
                  Icons.people,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const UsersScreen()),
                  ),
                ),

                _buildActionCard(
                  'Toutes les transactions',
                  'Voir toutes les transactions du système',
                  Icons.receipt,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TransactionsScreen()),
                  ),
                ),

                _buildActionCard(
                  'Facteurs d\'émission',
                  'Gérer les facteurs d\'émission carbone',
                  Icons.eco,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EmissionFactorsScreen()),
                  ),
                ),

                _buildActionCard(
                  'Règles des marchands',
                  'Configurer les règles de catégorisation automatique',
                  Icons.store,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MerchantRulesScreen()),
                  ),
                ),

                // Error display
                if (adminProvider.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red.shade600),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            adminProvider.errorMessage!,
                            style: TextStyle(color: Colors.red.shade800),
                          ),
                        ),
                        IconButton(
                          onPressed: adminProvider.clearError,
                          icon: Icon(Icons.close, color: Colors.red.shade600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryGreen),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}