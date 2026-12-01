import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../../core/services/api_service.dart';
import '../models/monthly_follow_model.dart';
import '../models/result_model.dart';

class ResultsProvider {
  final IApiService? apiService;

  ResultsProvider({this.apiService});

  List<ResultModel> getLatestResults() => const [];

  List<ResultModel> getAllResults() => const [];

  List<Map<String, dynamic>> getWinningProofs() => const [];

  List<MonthlyFollowModel> getMonthlyFollowNumbers() => const [];

  Future<List<ResultModel>> fetchResults({String? country}) async {
    if (apiService == null) return const [];
    final query = (country != null && country.isNotEmpty && country != 'All')
        ? {'country': country}
        : null;
    final res = await apiService!.getRequest(ApiConstants.resultsEndpoint, query: query);
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load results (${res.statusCode ?? 'network error'})');
    }
    if (res.body is List) {
      return (res.body as List)
          .map((e) => ResultModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return const [];
  }

  Future<List<Map<String, dynamic>>> fetchWinningProofs({String? country}) async {
    if (apiService == null) return const [];
    final query = (country != null && country.isNotEmpty && country != 'All')
        ? {'country': country}
        : null;
    final res = await apiService!.getRequest('${ApiConstants.resultsEndpoint}/proofs', query: query);
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load proofs (${res.statusCode ?? 'network error'})');
    }
    if (res.body is List) {
      return (res.body as List).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        if (m['badgeColor'] is int) {
          m['badgeColor'] = Color(m['badgeColor'] as int);
        } else if (m['badgeColor'] is! Color) {
          m['badgeColor'] = AppColors.goldLight;
        }
        return m;
      }).toList();
    }
    return const [];
  }

  Future<Map<String, dynamic>?> fetchMonthlyFollow({String? segment, String? country}) async {
    if (apiService == null) return null;
    final query = <String, dynamic>{};
    if (segment != null && segment.isNotEmpty) query['segment'] = segment;
    if (country != null && country.isNotEmpty) query['country'] = country;
    final res = await apiService!.getRequest(
      ApiConstants.monthlyFollowEndpoint,
      query: query.isNotEmpty ? query : null,
    );
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load follow numbers (${res.statusCode ?? 'network error'})');
    }
    if (res.body is Map) {
      return Map<String, dynamic>.from(res.body as Map);
    }
    return null;
  }
}
