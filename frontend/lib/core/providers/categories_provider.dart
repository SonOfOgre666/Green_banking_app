import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../api/graphql_client.dart';
import '../api/graphql_queries.dart';
import '../models/category.dart';

class CategoriesProvider with ChangeNotifier {
  final GraphQLClientService _clientService = GraphQLClientService();

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all categories
  Future<void> loadCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getAllCategories),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getAllCategories'] as List?;
      if (data != null) {
        _categories = data
            .map((json) => Category.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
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