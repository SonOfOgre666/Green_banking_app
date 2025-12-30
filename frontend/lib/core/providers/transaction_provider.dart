import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../api/graphql_client.dart';
import '../api/graphql_mutations.dart';
import '../api/graphql_queries.dart';
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  final GraphQLClientService _clientService = GraphQLClientService();

  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load user transactions
  Future<void> loadTransactions(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getUserTransactions),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getUserTransactions'] as List?;
      if (data != null) {
        _transactions = data
            .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
            .toList();

        // Sort by date descending
        _transactions.sort((a, b) => b.date.compareTo(a.date));
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create transaction
  Future<Transaction?> createTransaction({
    required double amount,
    required String currency,
    required String category,
    String? merchant,
    String? description,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.createTransaction),
          variables: {
            'input': {
              'amount': amount,
              'currency': currency,
              'category': category,
              'merchant': merchant,
              'description': description,
            },
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['createTransaction'];
      if (data != null) {
        final transaction = Transaction.fromJson(data);
        _transactions.insert(0, transaction);
        notifyListeners();
        return transaction;
      }

      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // Update transaction
  Future<bool> updateTransaction({
    required String id,
    required double amount,
    required String currency,
    required String category,
    String? merchant,
    String? description,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.updateTransaction),
          variables: {
            'id': id,
            'input': {
              'amount': amount,
              'currency': currency,
              'category': category,
              'merchant': merchant,
              'description': description,
            },
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['updateTransaction'];
      if (data != null) {
        final updatedTransaction = Transaction.fromJson(data);
        final index = _transactions.indexWhere((t) => t.id == id);
        if (index != -1) {
          _transactions[index] = updatedTransaction;
          notifyListeners();
        }
        return true;
      }

      return false;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Delete transaction
  Future<bool> deleteTransaction(String id) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.deleteTransaction),
          variables: {'id': id},
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final success = result.data?['deleteTransaction'] as bool?;
      if (success == true) {
        _transactions.removeWhere((t) => t.id == id);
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

// Get single transaction
  Future<Transaction?> getTransaction(String id) async {
    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getTransaction),
          variables: {'id': id},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getTransaction'];
      if (data != null) {
        return Transaction.fromJson(data);
      }

      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // Get transactions by category
  Future<List<Transaction>> getTransactionsByCategory(String category) async {
    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getTransactionsByCategory),
          variables: {'category': category},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getTransactionsByCategory'] as List?;
      if (data != null) {
        return data
            .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return [];
    }
  }

  // Filter transactions by category
  List<Transaction> getTransactionsByCategoryLocal(String category) {
    return _transactions.where((t) => t.category == category).toList();
  }

  // Get transactions for a specific month
  List<Transaction> getTransactionsForMonth(int year, int month) {
    return _transactions.where((t) {
      return t.date.year == year && t.date.month == month;
    }).toList();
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
