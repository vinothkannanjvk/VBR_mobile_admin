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
    final list = ApiService.unwrapList(res.body);
    return list
        .map((e) => ResultModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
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
    final list = ApiService.unwrapList(res.body);
    return list.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      final rawUrls = m['proofUrls'] ?? m['proof_urls'];
      final List<String> resolvedUrls = [];
      if (rawUrls is List) {
        for (final item in rawUrls) {
          final s = item?.toString().trim() ?? '';
          if (s.isNotEmpty) {
            final resolved = ApiConstants.resolveImageUrl(s);
            if (resolved.isNotEmpty) resolvedUrls.add(resolved);
          }
        }
      }
      final rawProof = (m['proofUrl'] ?? m['proof_url'])?.toString().trim();
      if (resolvedUrls.isEmpty && rawProof != null && rawProof.isNotEmpty) {
        final resolved = ApiConstants.resolveImageUrl(rawProof);
        if (resolved.isNotEmpty) resolvedUrls.add(resolved);
      }
      m['proofUrls'] = resolvedUrls;
      m['proofUrl'] = resolvedUrls.isNotEmpty ? resolvedUrls.first : '';
      final rawDocs = m['documentNames'] ?? m['document_names'];
      if (rawDocs is List) {
        m['documentNames'] = rawDocs.map((d) => d.toString()).toList();
      }
      if (m['badgeColor'] is int) {
        m['badgeColor'] = Color(m['badgeColor'] as int);
      } else if (m['badgeColor'] is String && m['badgeColor'].toString().startsWith('#')) {
        final hex = m['badgeColor'].toString().replaceFirst('#', '');
        final val = int.tryParse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
        m['badgeColor'] = val != null ? Color(val) : AppColors.goldLight;
      } else if (m['badgeColor'] is! Color) {
        m['badgeColor'] = AppColors.goldLight;
      }
      return m;
    }).toList();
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
    final unwrapped = ApiService.unwrapData(res.body);
    if (unwrapped is Map) {
      return Map<String, dynamic>.from(unwrapped);
    }
    return null;
  }
}
