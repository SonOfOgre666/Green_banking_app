import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/categories_provider.dart';
import '../../core/utils/format_utils.dart';
import '../../core/theme/app_theme.dart';
import 'create_transaction_screen.dart';
import 'transaction_detail_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTransactions();
    });
  }

  Future<void> _loadTransactions() async {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.id;

    if (userId != null) {
      await context.read<TransactionProvider>().loadTransactions(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, transactionProvider, child) {
          if (transactionProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          var transactions = transactionProvider.transactions;

          if (_selectedCategory != null) {
            transactions = transactions
                .where((t) => t.category == _selectedCategory)
                .toList();
          }

          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.receipt_long,
                    size: 64,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _selectedCategory != null
                        ? 'Aucune transaction dans cette catégorie'
                        : 'Aucune transaction',
                    style: AppTheme.bodyLarge.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  if (_selectedCategory != null) ...[
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategory = null;
                        });
                      },
                      child: const Text('Effacer le filtre'),
                    ),
                  ],
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadTransactions,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppTheme.primaryGreen.withValues(alpha: 0.1),
                      child: Text(
                        _getCategoryIcon(transaction.category),
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    title: Text(
                      transaction.merchantName ?? 'Transaction',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          _getCategoryDisplayName(transaction.category),
                          style: AppTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          FormatUtils.formatDate(transaction.date),
                          style: AppTheme.bodySmall,
                        ),
                      ],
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
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.mediumImpact.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            FormatUtils.formatCarbon(
                                transaction.carbonFootprint),
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.mediumImpact,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TransactionDetailScreen(transaction: transaction),
                        ),
                      );
                      if (result == true) {
                        _loadTransactions();
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'transactions_fab',
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateTransactionScreen(),
            ),
          );
          if (result == true) {
            _loadTransactions();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer<CategoriesProvider>(
          builder: (context, categoriesProvider, child) {
            final categories = categoriesProvider.categories;
            return AlertDialog(
              title: const Text('Filtrer par catégorie'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<String?>(
                      title: const Text('Toutes les catégories'),
                      value: null,
                      groupValue: _selectedCategory, // ignore: deprecated_member_use
                      onChanged: (value) { // ignore: deprecated_member_use
                        setState(() {
                          _selectedCategory = value;
                        });
                        Navigator.pop(context);
                      },
                    ),
                    ...categories.map((category) {
                      return RadioListTile<String?>(
                        title: Row(
                          children: [
                            Text(_getCategoryIcon(category.name)),
                            const SizedBox(width: 8),
                            Text(category.nameFr ?? category.name),
                          ],
                        ),
                        value: category.name,
                        groupValue: _selectedCategory, // ignore: deprecated_member_use
                        onChanged: (value) { // ignore: deprecated_member_use
                          setState(() {
                            _selectedCategory = value;
                          });
                          Navigator.pop(context);
                        },
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getCategoryIcon(String categoryName) {
    // Map category names to icons (you can expand this)
    switch (categoryName.toUpperCase()) {
      case 'FOOD':
      case 'ALIMENTATION':
        return '🍽️';
      case 'TRANSPORT':
        return '🚗';
      case 'SHOPPING':
      case 'ACHATS':
        return '🛒';
      case 'ENERGY':
      case 'ENERGIE':
        return '⚡';
      case 'SERVICES':
        return '🛠️';
      case 'ENTERTAINMENT':
      case 'LOISIRS':
        return '🎬';
      case 'TRAVEL':
      case 'VOYAGE':
        return '✈️';
      case 'HEALTHCARE':
      case 'SANTE':
        return '🏥';
      case 'EDUCATION':
        return '📚';
      case 'TECHNOLOGY':
      case 'TECH':
        return '💻';
      case 'FASHION':
      case 'MODE':
        return '👗';
      case 'HOME':
      case 'HEBERGEMENT':
        return '🏠';
      case 'GREEN':
      case 'VERT':
        return '🌱';
      default:
        return '📦';
    }
  }

  String _getCategoryDisplayName(String categoryName) {
    final categoriesProvider = context.read<CategoriesProvider>();
    try {
      final category = categoriesProvider.categories
          .firstWhere((c) => c.name == categoryName);
      return category.nameFr ?? categoryName;
    } catch (e) {
      return categoryName;
    }
  }
}
