import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../api/graphql_client.dart';
import '../api/graphql_mutations.dart';
import '../api/graphql_queries.dart';
import '../models/user.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthProvider with ChangeNotifier {
  final GraphQLClientService _clientService = GraphQLClientService();

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // Check if user is already logged in
  Future<void> checkAuthStatus() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final token = await _clientService.getToken();
      if (token != null) {
        await getCurrentUser();
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // Login
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.login),
          variables: {
            'input': {
              'email': email,
              'password': password,
            },
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['login'];
      if (data != null) {
        final token = data['token'] as String;
        final userData = data['user'];

        await _clientService.saveToken(token);
        await _clientService.saveUserId(userData['id'] as String);
        await _clientService.resetClient(); // Reset to use new token

        _user = User.fromJson(userData);
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }

      throw Exception('Login failed');
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // Register
  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.register),
          variables: {
            'input': {
              'email': email,
              'password': password,
              'firstName': firstName,
              'lastName': lastName,
              'phoneNumber': phoneNumber,
            },
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['register'];
      if (data != null) {
        final token = data['token'] as String;
        final userData = data['user'];

        await _clientService.saveToken(token);
        await _clientService.saveUserId(userData['id'] as String);
        await _clientService.resetClient();

        _user = User.fromJson(userData);
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }

      throw Exception('Registration failed');
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // Get current user
  Future<void> getCurrentUser() async {
    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getCurrentUser),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getCurrentUser'];
      if (data != null) {
        _user = User.fromJson(data);
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = _extractErrorMessage(e);
    }
    notifyListeners();
  }

  // Update profile
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
  }) async {
    _errorMessage = null;

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.updateUserProfile),
          variables: {
            'input': {
              if (firstName != null) 'firstName': firstName,
              if (lastName != null) 'lastName': lastName,
              if (phoneNumber != null) 'phoneNumber': phoneNumber,
            },
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['updateUserProfile'];
      if (data != null) {
        _user = User.fromJson(data);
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

  // Change password
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    _errorMessage = null;

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.changePassword),
          variables: {
            'oldPassword': oldPassword,
            'newPassword': newPassword,
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final success = result.data?['changePassword'] as bool?;
      return success ?? false;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Update carbon budget
  Future<bool> updateCarbonBudget(double budget) async {
    _errorMessage = null;

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.updateCarbonBudget),
          variables: {
            'budget': budget,
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['updateCarbonBudget'];
      if (data != null) {
        _user = User.fromJson(data);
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

  Future<void> logout() async {
    _user = null;
    _status = AuthStatus.unauthenticated;
    await _clientService.clearStorage();
    notifyListeners();
  }
}
