import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../constants.dart';

class GraphQLClientService {
  static final GraphQLClientService _instance = GraphQLClientService._internal();
  factory GraphQLClientService() => _instance;
  GraphQLClientService._internal();

  final _secureStorage = const FlutterSecureStorage();
  GraphQLClient? _client;

  Future<GraphQLClient> getClient() async {
    if (_client != null) return _client!;

    final httpLink = HttpLink(AppConstants.graphqlEndpoint);

    final authLink = AuthLink(
      getToken: () async {
        final token = await _secureStorage.read(key: AppConstants.authTokenKey);
        return token != null ? 'Bearer $token' : null;
      },
    );

    final link = authLink.concat(httpLink);

    _client = GraphQLClient(
      link: link,
      cache: GraphQLCache(store: InMemoryStore()),
    );

    return _client!;
  }

  Future<void> resetClient() async {
    _client = null;
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: AppConstants.authTokenKey);
  }

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: AppConstants.authTokenKey, value: token);
  }

  Future<void> deleteToken() async {
    await _secureStorage.delete(key: AppConstants.authTokenKey);
  }

  Future<void> saveUserId(String userId) async {
    await _secureStorage.write(key: AppConstants.userIdKey, value: userId);
  }

  Future<String?> getUserId() async {
    return await _secureStorage.read(key: AppConstants.userIdKey);
  }

  Future<void> deleteUserId() async {
    await _secureStorage.delete(key: AppConstants.userIdKey);
  }

  Future<void> clearStorage() async {
    await _secureStorage.deleteAll();
    _client = null;
  }
}
