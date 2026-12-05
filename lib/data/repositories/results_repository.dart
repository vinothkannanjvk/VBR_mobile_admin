import '../../core/constants/api_constants.dart';
import '../models/monthly_follow_model.dart';
import '../models/result_model.dart';
import '../providers/results_provider.dart';

class ResultsRepository {
  final ResultsProvider provider;
  final List<Map<String, dynamic>> _winningProofs = [];
  final Map<String, String> _monthlyFollowImages = {};
  final List<ResultModel> _cachedResults = [];

  ResultsRepository({required this.provider});

  List<ResultModel> getLatestResults() => List.unmodifiable(_cachedResults);

  List<ResultModel> getAllResults() => List.unmodifiable(_cachedResults);

  List<Map<String, dynamic>> getWinningProofs() => List.unmodifiable(_winningProofs);

  void addOrUpdateProof(Map<String, dynamic> proof) {
    final seg = proof['segment']?.toString();
    if (seg != null && seg.isNotEmpty) {
      _winningProofs.removeWhere((p) => p['segment']?.toString() == seg);
    }
    _winningProofs.insert(0, proof);
  }

  List<MonthlyFollowModel> getMonthlyFollowNumbers() => const [];

  String? getMonthlyFollowImage(String segmentKey) {
    return _monthlyFollowImages[segmentKey] ??
        _monthlyFollowImages['Malaysia_$segmentKey'];
  }

  void setMonthlyFollowImage(String segmentKey, String imagePath) {
    _monthlyFollowImages[segmentKey] = imagePath;
    if (!segmentKey.startsWith('Malaysia_') &&
        segmentKey != 'Singapore' &&
        segmentKey != 'India' &&
        segmentKey != 'singapore_pools' &&
        segmentKey != 'kerala_dear') {
      _monthlyFollowImages['Malaysia_$segmentKey'] = imagePath;
    }
  }

  Future<List<ResultModel>> fetchLatestResults() async {
    if (provider.apiService == null) {
      return List.unmodifiable(_cachedResults);
    }
    final list = await provider.fetchResults();
    _cachedResults
      ..clear()
      ..addAll(list);
    return list;
  }

  Future<List<ResultModel>> fetchAllResults({String? country}) async {
    if (provider.apiService == null) {
      if (country == null || country.isEmpty || country == 'All') {
        return List.unmodifiable(_cachedResults);
      }
      return _cachedResults.where((r) => r.filterCategory == country).toList();
    }
    final list = await provider.fetchResults(country: country);
    if (country == null || country.isEmpty || country == 'All') {
      _cachedResults
        ..clear()
        ..addAll(list);
    }
    return list;
  }

  Future<List<Map<String, dynamic>>> fetchWinningProofs({String? country}) async {
    if (provider.apiService == null) {
      return getWinningProofs();
    }
    final list = await provider.fetchWinningProofs(country: country);
    if (country == null || country.isEmpty || country == 'All') {
      _winningProofs
        ..clear()
        ..addAll(list);
      return getWinningProofs();
    }
    return list;
  }

  Future<Map<String, dynamic>?> fetchMonthlyFollowData({String? segment, String? country}) async {
    if (provider.apiService == null) return null;
    final data = await provider.fetchMonthlyFollow(segment: segment, country: country);
    if (data != null && data['images'] is Map) {
      if (segment != null && segment.isNotEmpty) {
        _monthlyFollowImages.remove(segment);
        _monthlyFollowImages.remove('Malaysia_$segment');
      }
      final imgs = data['images'] as Map;
      imgs.forEach((k, v) {
        if (v != null) {
          final raw = v.toString();
          setMonthlyFollowImage(
            k.toString(),
            raw.isNotEmpty ? ApiConstants.resolveImageUrl(raw) : '',
          );
        }
      });
    } else if (data != null && data['images'] is List) {
      if (segment != null && segment.isNotEmpty) {
        _monthlyFollowImages.remove(segment);
        _monthlyFollowImages.remove('Malaysia_$segment');
      }
      for (final item in (data['images'] as List)) {
        if (item is Map) {
          final keyName = item['keyName']?.toString();
          final seg = item['segment']?.toString();
          final rawUrl = item['imageUrl']?.toString();
          final url = (rawUrl != null && rawUrl.isNotEmpty)
              ? ApiConstants.resolveImageUrl(rawUrl)
              : '';
          if (keyName != null && keyName.isNotEmpty) {
            setMonthlyFollowImage(keyName, url);
          }
          if (seg != null && seg.isNotEmpty) {
            setMonthlyFollowImage(seg, url);
          }
        }
      }
    }
    return data;
  }
}
