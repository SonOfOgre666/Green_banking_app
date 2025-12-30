import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../api/graphql_client.dart';
import '../api/graphql_queries.dart';
import '../api/graphql_mutations.dart';
import '../models/eco_suggestion.dart';

class EcoSuggestionProvider with ChangeNotifier {
  final GraphQLClientService _clientService = GraphQLClientService();

  List<EcoSuggestion> _suggestions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<EcoSuggestion> get suggestions => _suggestions;
  List<EcoSuggestion> get unreadSuggestions =>
      _suggestions.where((s) => !s.isRead).toList();
  int get unreadCount => unreadSuggestions.length;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load eco suggestions
  Future<void> loadSuggestions(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getEcoSuggestions),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getEcoSuggestions'] as List?;
      if (data != null) {
        _suggestions = data
            .map((json) => EcoSuggestion.fromJson(json as Map<String, dynamic>))
            .toList();

        // Sort by priority and then by date
        _suggestions.sort((a, b) {
          final priorityCompare = b.priority.compareTo(a.priority);
          if (priorityCompare != 0) return priorityCompare;
          return b.createdAt.compareTo(a.createdAt);
        });
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Generate new suggestions
  Future<bool> generateSuggestions(String userId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.generateEcoSuggestions),
          variables: {'userId': userId},
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['generateEcoSuggestions'] as List?;
      if (data != null) {
        _suggestions = data
            .map((json) => EcoSuggestion.fromJson(json as Map<String, dynamic>))
            .toList();
        _suggestions.sort((a, b) {
          final priorityCompare = b.priority.compareTo(a.priority);
          if (priorityCompare != 0) return priorityCompare;
          return b.createdAt.compareTo(a.createdAt);
        });
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Mark suggestion as read
  Future<bool> markAsRead(String suggestionId) async {
    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.markSuggestionAsRead),
          variables: {'suggestionId': suggestionId},
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final index = _suggestions.indexWhere((s) => s.id == suggestionId);
      if (index != -1) {
        _suggestions[index] = _suggestions[index].copyWith(isRead: true);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Extract error message
  String _extractErrorMessage(dynamic error) {
    if (error is OperationException) {
      if (error.graphqlErrors.isNotEmpty) {
        return error.graphqlErrors.first.message;
      }
      if (error.linkException != null) {
        return 'Erreur de connexion au serveur';
      }
    }
    return error.toString();
  }
}
