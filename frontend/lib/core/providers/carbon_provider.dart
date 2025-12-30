import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../api/graphql_client.dart';
import '../api/graphql_queries.dart';
import '../api/graphql_mutations.dart';
import '../models/monthly_summary.dart';
import '../models/carbon_stats.dart';
import '../models/category_breakdown.dart';
import '../models/carbon_report.dart';

class CarbonProvider with ChangeNotifier {
  final GraphQLClientService _clientService = GraphQLClientService();

  CarbonStats? _carbonStats;
  List<CategoryBreakdown> _categoryBreakdown = [];
  List<double> _monthlyHistory = [];
  List<CarbonReport> _reports = [];
  bool _isLoading = false;
  String? _errorMessage;

  CarbonStats? get carbonStats => _carbonStats;
  List<CategoryBreakdown> get categoryBreakdown => _categoryBreakdown;
  List<double> get monthlyHistory => _monthlyHistory;
  List<CarbonReport> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load carbon stats
  Future<void> loadCarbonStats(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getCarbonStats),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getCarbonStats'];
      if (data != null) {
        _carbonStats = CarbonStats.fromJson(data);
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load category breakdown
  Future<void> loadCategoryBreakdown(String userId) async {
    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getCategoryBreakdown),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getCategoryBreakdown'] as List?;
      if (data != null) {
        _categoryBreakdown = data
            .map((json) =>
                CategoryBreakdown.fromJson(json as Map<String, dynamic>))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
    }
  }

  // Load monthly history
  Future<void> loadMonthlyHistory(String userId) async {
    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getMonthlyHistoricalCarbon),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getMonthlyHistoricalCarbon'] as List?;
      if (data != null) {
        _monthlyHistory = data.map((e) => (e as num).toDouble()).toList();
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
    }
  }

  // Load all carbon reports
  Future<void> loadCarbonReports(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getAllCarbonReports),
          variables: {'userId': userId},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getAllCarbonReports'] as List?;
      if (data != null) {
        _reports = data
            .map((json) => CarbonReport.fromJson(json as Map<String, dynamic>))
            .toList();
        _reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Generate monthly report
  Future<CarbonReport?> generateMonthlyReport(
      String userId, int year, int month) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final client = await _clientService.getClient();

      final result = await client.mutate(
        MutationOptions(
          document: gql(GraphQLMutations.generateMonthlyReport),
          variables: {
            'userId': userId,
            'year': year,
            'month': month,
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['generateMonthlyReport'];
      if (data != null) {
        final report = CarbonReport.fromJson(data);
        _reports.insert(0, report);
        notifyListeners();
        return report;
      }

      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // Get monthly summary
  Future<MonthlySummary?> getMonthlySummary(String userId, int year, int month) async {
    try {
      final client = await _clientService.getClient();

      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getMonthlySummary),
          variables: {
            'userId': userId,
            'year': year,
            'month': month,
          },
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['getMonthlySummary'];
      if (data != null) {
        return MonthlySummary.fromJson(data);
      }

      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      notifyListeners();
      return null;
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
}
