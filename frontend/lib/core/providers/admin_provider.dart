import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../api/graphql_client.dart';
import '../api/graphql_queries.dart';
import '../api/graphql_mutations.dart';
import '../models/user.dart';
import '../models/transaction.dart';
import '../models/emission_factor.dart';
import '../models/merchant_rule.dart';
import '../models/bulk_import.dart';
import '../models/account.dart';

class AdminProvider with ChangeNotifier {
  final GraphQLClientService _clientService = GraphQLClientService();

  List<User> _users = [];
  List<Transaction> _allTransactions = [];
  List<EmissionFactor> _emissionFactors = [];
  List<MerchantRule> _merchantRules = [];
  final List<BulkImport> _bulkImports = [];
  final List<Account> _accounts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<User> get users => _users;
  List<Transaction> get allTransactions => _allTransactions;
  List<EmissionFactor> get emissionFactors => _emissionFactors;
  List<MerchantRule> get merchantRules => _merchantRules;
  List<BulkImport> get bulkImports => _bulkImports;
  List<Account> get accounts => _accounts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all users
  Future<void> loadAllUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getAllUsers),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getAllUsers'] as List?;
      if (data != null) {
        _users = data
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load all transactions
  Future<void> loadAllTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getAllTransactions),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getAllTransactions'] as List?;
      if (data != null) {
        _allTransactions = data
            .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
            .toList();
        _allTransactions.sort((a, b) => b.date.compareTo(a.date));
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load emission factors
  Future<void> loadEmissionFactors() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getEmissionFactors),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getEmissionFactors'] as List?;
      if (data != null) {
        _emissionFactors = data
            .map((json) => EmissionFactor.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load merchant rules
  Future<void> loadMerchantRules() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getMerchantRules),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getMerchantRules'] as List?;
      if (data != null) {
        _merchantRules = data
            .map((json) => MerchantRule.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update carbon factor
  Future<bool> updateCarbonFactor(String category, double factor) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.updateCarbonFactor),
          variables: {
            'category': category,
            'factor': factor,
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['updateCarbonFactor'];
      if (data != null) {
        final updatedFactor = EmissionFactor.fromJson(data);
        final index = _emissionFactors.indexWhere((f) => f.category.name == category);
        if (index != -1) {
          _emissionFactors[index] = updatedFactor;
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

  // Create merchant rule
  Future<bool> createMerchantRule(String merchantPattern, String categoryName, int priority) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.createMerchantRule),
          variables: {
            'merchantPattern': merchantPattern,
            'categoryName': categoryName,
            'priority': priority,
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['createMerchantRule'];
      if (data != null) {
        final newRule = MerchantRule.fromJson(data);
        _merchantRules.add(newRule);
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

  // Update merchant rule
  Future<bool> updateMerchantRule(String id, bool isActive) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.updateMerchantRule),
          variables: {
            'id': id,
            'isActive': isActive,
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['updateMerchantRule'];
      if (data != null) {
        final updatedRule = MerchantRule.fromJson(data);
        final index = _merchantRules.indexWhere((r) => r.id == id);
        if (index != -1) {
          _merchantRules[index] = updatedRule;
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

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Get individual user by ID
  Future<User?> getUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getUser),
          variables: {'id': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getUser'];
      if (data != null) {
        return User.fromJson(data);
      }
      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get user bulk imports
  Future<List<BulkImport>> getUserBulkImports(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getUserBulkImports),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getUserBulkImports'] as List?;
      if (data != null) {
        return data.map((json) => BulkImport.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get specific bulk import
  Future<BulkImport?> getBulkImport(String importId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getBulkImport),
          variables: {'id': importId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getBulkImport'];
      if (data != null) {
        return BulkImport.fromJson(data);
      }
      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get user accounts
  Future<List<Account>> getUserAccounts(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getUserAccounts),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getUserAccounts'] as List?;
      if (data != null) {
        return data.map((json) => Account.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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