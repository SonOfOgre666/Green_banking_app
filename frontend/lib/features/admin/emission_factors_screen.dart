import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/models/emission_factor.dart';
import '../../core/theme/app_theme.dart';

class EmissionFactorsScreen extends StatefulWidget {
  const EmissionFactorsScreen({super.key});

  @override
  State<EmissionFactorsScreen> createState() => _EmissionFactorsScreenState();
}

class _EmissionFactorsScreenState extends State<EmissionFactorsScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCategory;
  final _factorController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Facteurs d\'émission'),
        backgroundColor: AppTheme.primaryGreen,
      ),
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, child) {
          if (adminProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final factors = adminProvider.emissionFactors;

          return Column(
            children: [
              // Add new factor button
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => _showAddFactorDialog(context, adminProvider),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter/Modifier un facteur'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              // Factors list
              Expanded(
                child: factors.isEmpty
                    ? const Center(
                        child: Text('Aucun facteur d\'émission trouvé'),
                      )
                    : ListView.builder(
                        itemCount: factors.length,
                        itemBuilder: (context, index) {
                          final factor = factors[index];
                          return _buildFactorCard(factor);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFactorCard(EmissionFactor factor) {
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
                    color: AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    factor.category.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${factor.factorValue} ${factor.unit}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (factor.category.description != null)
              Text(
                factor.category.description!,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  'Effectif depuis: ${factor.effectiveDate}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                if (factor.endDate != null) ...[
                  const SizedBox(width: 16),
                  Icon(Icons.cancel, size: 16, color: Colors.red.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Fin: ${factor.endDate}',
                    style: TextStyle(color: Colors.red.shade600),
                  ),
                ],
              ],
            ),
            if (factor.source != null) ...[
              const SizedBox(height: 4),
              Text(
                'Source: ${factor.source}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddFactorDialog(BuildContext context, AdminProvider adminProvider) {
    final categories = adminProvider.emissionFactors
        .map((f) => f.category.name)
        .toSet()
        .toList();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Modifier facteur d\'émission'),
              content: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Catégorie',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value;
                          // Pre-fill with current value
                          final currentFactor = adminProvider.emissionFactors
                              .firstWhere((f) => f.category.name == value);
                          _factorController.text = currentFactor.factorValue.toString();
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez sélectionner une catégorie';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _factorController,
                      decoration: const InputDecoration(
                        labelText: 'Facteur d\'émission (gCO2e/EUR)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer un facteur';
                        }
                        final factor = double.tryParse(value);
                        if (factor == null || factor <= 0) {
                          return 'Veuillez entrer un nombre positif';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate() && _selectedCategory != null) {
                      final factor = double.parse(_factorController.text);
                      Navigator.pop(context);

                      final success = await adminProvider.updateCarbonFactor(
                        _selectedCategory!,
                        factor,
                      );

                      if (success) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Facteur mis à jour'),
                              backgroundColor: AppTheme.primaryGreen,
                            ),
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(adminProvider.errorMessage ?? 'Erreur lors de la mise à jour'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _factorController.dispose();
    super.dispose();
  }
}