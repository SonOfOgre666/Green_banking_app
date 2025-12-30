import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/eco_suggestion_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';
import '../../core/constants.dart';

class EcoSuggestionsScreen extends StatefulWidget {
  const EcoSuggestionsScreen({super.key});

  @override
  State<EcoSuggestionsScreen> createState() => _EcoSuggestionsScreenState();
}

class _EcoSuggestionsScreenState extends State<EcoSuggestionsScreen> {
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
      await context.read<EcoSuggestionProvider>().loadSuggestions(userId);
    }
  }

  Future<void> _generateSuggestions() async {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.id;

    if (userId == null) return;

    final provider = context.read<EcoSuggestionProvider>();
    final success = await provider.generateSuggestions(userId);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nouvelles suggestions générées'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: AppTheme.highImpact,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suggestions écologiques'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: Consumer<EcoSuggestionProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.suggestions.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.eco,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aucune suggestion disponible',
                      style: AppTheme.bodyLarge.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _generateSuggestions,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Générer des suggestions'),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with generate button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${provider.suggestions.length} suggestion${provider.suggestions.length > 1 ? 's' : ''}',
                        style: AppTheme.heading3,
                      ),
                      TextButton.icon(
                        onPressed: _generateSuggestions,
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: const Text('Générer'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Suggestions list
                  ...provider.suggestions.map((suggestion) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _showSuggestionDetails(context, suggestion),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header with priority badge
                              Row(
                                children: [
                                  // Category icon
                                  if (suggestion.categoryName != null)
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          AppConstants.categoryIcons[suggestion.categoryName] ?? '💡',
                                          style: const TextStyle(fontSize: 20),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 12),
                                  // Title and priority
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          suggestion.title,
                                          style: AppTheme.bodyLarge.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            _buildPriorityBadge(suggestion.priority),
                                            const SizedBox(width: 8),
                                            Text(
                                              _getSuggestionTypeLabel(suggestion.suggestionType),
                                              style: AppTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Unread indicator
                                  if (!suggestion.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.primaryGreen,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Description
                              Text(
                                suggestion.description,
                                style: AppTheme.bodyMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Potential savings
                              if (suggestion.potentialSavingG != null && suggestion.potentialSavingG! > 0) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentGreen.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.savings,
                                        size: 16,
                                        color: AppTheme.primaryGreen,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Économie: ${FormatUtils.formatCarbon(suggestion.potentialSavingG! / 1000)}',
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.primaryGreen,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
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
    );
  }

  Widget _buildPriorityBadge(int priority) {
    Color color;
    String label;

    if (priority >= 3) {
      color = AppTheme.highImpact;
      label = 'Haute';
    } else if (priority >= 2) {
      color = AppTheme.mediumImpact;
      label = 'Moyenne';
    } else {
      color = AppTheme.lowImpact;
      label = 'Basse';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: AppTheme.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }

  String _getSuggestionTypeLabel(String type) {
    switch (type) {
      case 'REDUCE_CATEGORY':
        return 'Réduire la catégorie';
      case 'SWITCH_ALTERNATIVE':
        return 'Alternative verte';
      case 'OPTIMIZE_SPENDING':
        return 'Optimiser les dépenses';
      case 'SEASONAL_TIP':
        return 'Conseil saisonnier';
      default:
        return type;
    }
  }

  void _showSuggestionDetails(BuildContext context, suggestion) {
    // Capture context before any async operations
    if (!mounted) return;
    
    // Mark as read asynchronously (fire and forget)
    final provider = context.read<EcoSuggestionProvider>();
    if (!suggestion.isRead) {
      provider.markAsRead(suggestion.id);
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          suggestion.title,
          style: AppTheme.heading3,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category and priority
              Row(
                children: [
                  _buildPriorityBadge(suggestion.priority),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getSuggestionTypeLabel(suggestion.suggestionType),
                      style: AppTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              if (suggestion.categoryName != null) ...[
                const SizedBox(height: 8),
                Chip(
                  avatar: Text(
                    AppConstants.categoryIcons[suggestion.categoryName] ?? '📦',
                    style: const TextStyle(fontSize: 16),
                  ),
                  label: Text(
                    AppConstants.categoryNames[suggestion.categoryName] ?? suggestion.categoryName!,
                  ),
                  backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                ),
              ],
              const SizedBox(height: 16),
              // Description
              Text(
                suggestion.description,
                style: AppTheme.bodyMedium,
              ),
              // Potential savings
              if (suggestion.potentialSavingG != null && suggestion.potentialSavingG! > 0) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.savings,
                            color: AppTheme.primaryGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Économie potentielle',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        FormatUtils.formatCarbon(suggestion.potentialSavingG! / 1000),
                        style: AppTheme.heading2.copyWith(
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Créé le ${FormatUtils.formatDate(suggestion.createdAt)}',
                style: AppTheme.bodySmall.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
