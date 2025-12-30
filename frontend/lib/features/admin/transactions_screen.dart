import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/models/transaction.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Toutes les transactions'),
        backgroundColor: AppTheme.primaryGreen,
      ),
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, child) {
          if (adminProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = adminProvider.allTransactions;

          if (transactions.isEmpty) {
            return const Center(
              child: Text('Aucune transaction trouvée'),
            );
          }

          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return _buildTransactionCard(transaction);
            },
          );
        },
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(transaction.category),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    transaction.category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  FormatUtils.formatCurrency(transaction.amount, transaction.currency),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              transaction.merchantName ?? 'Marchand inconnu',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (transaction.description != null && transaction.description!.isNotEmpty)
              Text(
                transaction.description!,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.eco, size: 16, color: Colors.green.shade600),
                const SizedBox(width: 4),
                Text(
                  '${FormatUtils.formatCarbon(transaction.carbonFootprint)} CO₂',
                  style: TextStyle(
                    color: Colors.green.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  FormatUtils.formatDate(transaction.date),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toUpperCase()) {
      case 'FOOD':
        return Colors.orange;
      case 'TRANSPORT':
        return Colors.blue;
      case 'SHOPPING':
        return Colors.purple;
      case 'ENERGY':
        return Colors.yellow.shade700;
      case 'SERVICES':
        return Colors.teal;
      case 'ENTERTAINMENT':
        return Colors.pink;
      case 'TRAVEL':
        return Colors.indigo;
      case 'HEALTHCARE':
        return Colors.red;
      case 'EDUCATION':
        return Colors.green;
      case 'TECHNOLOGY':
        return Colors.cyan;
      case 'FASHION':
        return Colors.pink.shade300;
      case 'HOME':
        return Colors.brown;
      case 'GREEN':
        return Colors.lightGreen;
      default:
        return Colors.grey;
    }
  }
}