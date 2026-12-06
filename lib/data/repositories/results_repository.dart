import '../../core/constants/api_constants.dart';
import '../models/monthly_follow_model.dart';
import '../models/result_model.dart';
import '../providers/results_provider.dart';

class ResultsRepository {
  final ResultsProvider provider;
  final List<Map<String, dynamic>> _winningProofs = [];
  final Map<String, String> _monthlyFollowImages = {};
  final Map<String, List<String>> _monthlyFollowImageLists = {};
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
    final list = getMonthlyFollowImages(segmentKey);
    if (list.isNotEmpty) return list.first;
    return _monthlyFollowImages[segmentKey] ??
        _monthlyFollowImages['Malaysia_$segmentKey'];
  }

  List<String> getMonthlyFollowImages(String segmentKey) {
    final direct = _monthlyFollowImageLists[segmentKey];
    if (direct != null && direct.isNotEmpty) return List<String>.unmodifiable(direct);
    final prefixed = _monthlyFollowImageLists['Malaysia_$segmentKey'];
    if (prefixed != null && prefixed.isNotEmpty) return List<String>.unmodifiable(prefixed);
    final single = _monthlyFollowImages[segmentKey] ?? _monthlyFollowImages['Malaysia_$segmentKey'];
    if (single != null && single.trim().isNotEmpty) return [single.trim()];
    return const [];
  }

  void setMonthlyFollowImage(String segmentKey, String imagePath) {
    final trimmed = imagePath.trim();
    setMonthlyFollowImages(
      segmentKey,
      trimmed.isNotEmpty ? [trimmed] : const [],
    );
  }

  void setMonthlyFollowImages(String segmentKey, List<String> imagePaths) {
    final cleaned = imagePaths.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    _monthlyFollowImageLists[segmentKey] = cleaned;
    _monthlyFollowImages[segmentKey] = cleaned.isNotEmpty ? cleaned.first : '';
    if (!segmentKey.startsWith('Malaysia_') &&
        segmentKey != 'Singapore' &&
        segmentKey != 'India' &&
        segmentKey != 'singapore_pools' &&
        segmentKey != 'kerala_dear') {
      _monthlyFollowImageLists['Malaysia_$segmentKey'] = cleaned;
      _monthlyFollowImages['Malaysia_$segmentKey'] = cleaned.isNotEmpty ? cleaned.first : '';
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
    if (data == null) return null;

    if (segment != null && segment.isNotEmpty) {
      setMonthlyFollowImages(segment, const []);
      setMonthlyFollowImages('Malaysia_$segment', const []);
    }
    if (country != null && country.isNotEmpty) {
      setMonthlyFollowImages(country, const []);
    }

    bool populatedFromItems = false;
    if (data['imageItems'] is List) {
      for (final item in (data['imageItems'] as List)) {
        if (item is Map) {
          final keyName = item['keyName']?.toString() ?? '';
          final seg = item['segment']?.toString() ?? '';
          final rawList = item['imageUrls'] is List ? item['imageUrls'] as List : const [];
          final urls = rawList
              .map((u) => ApiConstants.resolveImageUrl(u?.toString()))
              .where((u) => u.isNotEmpty)
              .toList();
          if (urls.isEmpty) {
            final single = ApiConstants.resolveImageUrl(item['imageUrl']?.toString());
            if (single.isNotEmpty) urls.add(single);
          }
          if (keyName.isNotEmpty) {
            setMonthlyFollowImages(keyName, urls);
            populatedFromItems = true;
          }
          if (seg.isNotEmpty) {
            setMonthlyFollowImages(seg, urls);
            populatedFromItems = true;
          }
        }
      }
    }

    if (!populatedFromItems && data['imageLists'] is Map) {
      (data['imageLists'] as Map).forEach((k, v) {
        if (v is List) {
          final urls = v
              .map((u) => ApiConstants.resolveImageUrl(u?.toString()))
              .where((u) => u.isNotEmpty)
              .toList();
          setMonthlyFollowImages(k.toString(), urls);
          populatedFromItems = true;
        }
      });
    }

    if (!populatedFromItems) {
      if (data['images'] is Map) {
        (data['images'] as Map).forEach((k, v) {
          if (v != null) {
            final raw = v.toString();
            setMonthlyFollowImage(
              k.toString(),
              raw.isNotEmpty ? ApiConstants.resolveImageUrl(raw) : '',
            );
          }
        });
      } else if (data['images'] is List) {
        for (final item in (data['images'] as List)) {
          if (item is Map) {
            final keyName = item['keyName']?.toString();
            final seg = item['segment']?.toString();
            final rawList = item['imageUrls'] is List ? item['imageUrls'] as List : const [];
            final urls = rawList
                .map((u) => ApiConstants.resolveImageUrl(u?.toString()))
                .where((u) => u.isNotEmpty)
                .toList();
            if (urls.isEmpty) {
              final rawUrl = item['imageUrl']?.toString();
              final url = (rawUrl != null && rawUrl.isNotEmpty)
                  ? ApiConstants.resolveImageUrl(rawUrl)
                  : '';
              if (url.isNotEmpty) urls.add(url);
            }
            if (keyName != null && keyName.isNotEmpty) {
              setMonthlyFollowImages(keyName, urls);
            }
            if (seg != null && seg.isNotEmpty) {
              setMonthlyFollowImages(seg, urls);
            }
          }
        }
      }
    }
    return data;
  }
}
