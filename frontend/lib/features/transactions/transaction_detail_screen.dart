import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/transaction.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';
import '../../core/constants.dart';

class TransactionDetailScreen extends StatelessWidget {
  final Transaction transaction;

  const TransactionDetailScreen({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la transaction'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _handleDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      FormatUtils.formatCurrency(
                          transaction.amount, transaction.currency),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.mediumImpact.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.eco,
                            color: AppTheme.mediumImpact,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            FormatUtils.formatCarbon(
                                transaction.carbonFootprint),
                            style: AppTheme.bodyLarge.copyWith(
                              color: AppTheme.mediumImpact,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Details Section
            const Text(
              'Informations',
              style: AppTheme.heading3,
            ),
            const SizedBox(height: 12),

            _buildDetailItem(
              icon: Icons.category,
              label: 'Catégorie',
              value: Row(
                children: [
                  Text(AppConstants.categoryIcons[transaction.category] ?? '📦'),
                  const SizedBox(width: 8),
                  Text(
                    AppConstants.categoryNames[transaction.category] ??
                        transaction.category,
                  ),
                ],
              ),
            ),

            if (transaction.merchantName != null)
              _buildDetailItem(
                icon: Icons.store,
                label: 'Marchand',
                value: Text(transaction.merchantName!),
              ),

            _buildDetailItem(
              icon: Icons.calendar_today,
              label: 'Date',
              value: Text(FormatUtils.formatDate(transaction.date)),
            ),

            _buildDetailItem(
              icon: Icons.attach_money,
              label: 'Devise',
              value: Text(transaction.currency),
            ),

            if (transaction.description != null &&
                transaction.description!.isNotEmpty)
              _buildDetailItem(
                icon: Icons.description,
                label: 'Description',
                value: Text(transaction.description!),
              ),

            const SizedBox(height: 24),

            // Timestamps
            const Text(
              'Autres informations',
              style: AppTheme.heading3,
            ),
            const SizedBox(height: 12),

            _buildDetailItem(
              icon: Icons.schedule,
              label: 'Créée le',
              value: Text(FormatUtils.formatDateTime(transaction.createdAt)),
            ),

            _buildDetailItem(
              icon: Icons.update,
              label: 'Modifiée le',
              value: Text(FormatUtils.formatDateTime(transaction.updatedAt)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required Widget value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryGreen),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  DefaultTextStyle(
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    child: value,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer la transaction'),
          content: const Text(
            'Êtes-vous sûr de vouloir supprimer cette transaction? Cette action est irréversible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.highImpact,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final transactionProvider = context.read<TransactionProvider>();
    final success = await transactionProvider.deleteTransaction(transaction.id);

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaction supprimée'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
      Navigator.pop(context, true);
    } else if (transactionProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(transactionProvider.errorMessage!),
          backgroundColor: AppTheme.highImpact,
        ),
      );
    }
  }
}
