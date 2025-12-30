import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/providers/categories_provider.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';

class CreateTransactionScreen extends StatefulWidget {
  const CreateTransactionScreen({super.key});

  @override
  State<CreateTransactionScreen> createState() =>
      _CreateTransactionScreenState();
}

class _CreateTransactionScreenState extends State<CreateTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategory;
  String _selectedCurrency = 'EUR';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoriesProvider = context.read<CategoriesProvider>();
      if (categoriesProvider.categories.isNotEmpty) {
        _selectedCategory = categoriesProvider.categories.first.name;
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) return;

    final transactionProvider = context.read<TransactionProvider>();

    final transaction = await transactionProvider.createTransaction(
      amount: double.parse(_amountController.text),
      currency: _selectedCurrency,
      category: _selectedCategory!,
      merchant: _merchantController.text.trim().isEmpty
          ? null
          : _merchantController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
    );

    if (!mounted) return;

    if (transaction != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Transaction créée! Empreinte: ${transaction.carbonFootprint.toStringAsFixed(0)}g CO₂'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle transaction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Amount
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: 'Montant',
                  prefixIcon: const Icon(Icons.euro),
                  suffixText: _selectedCurrency,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un montant';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Montant invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Currency
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: _selectedCurrency,
                decoration: const InputDecoration(
                  labelText: 'Devise',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                items: AppConstants.currencies.map((currency) {
                  return DropdownMenuItem(
                    value: currency,
                    child: Text(currency),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCurrency = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Category
              Consumer<CategoriesProvider>(
                builder: (context, categoriesProvider, child) {
                  final categories = categoriesProvider.categories;
                  return DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem(
                        value: category.name,
                        child: Row(
                          children: [
                            Text(_getCategoryIcon(category.name)),
                            const SizedBox(width: 8),
                            Text(category.nameFr ?? category.name),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      }
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // Merchant
              TextFormField(
                controller: _merchantController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Marchand (optionnel)',
                  prefixIcon: Icon(Icons.store),
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (optionnel)',
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Info Card
              Card(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.primaryGreen),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'L\'empreinte carbone sera calculée automatiquement',
                          style: TextStyle(color: AppTheme.primaryGreen),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Create Button
              ElevatedButton(
                onPressed: _handleCreate,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Créer la transaction',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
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
}
