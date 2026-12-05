import '../../core/widgets/country_flag.dart';
import '../models/admin_model.dart';
import '../models/prediction_model.dart';
import '../providers/prediction_provider.dart';

class PredictionRepository {
  final PredictionProvider provider;
  final Map<String, PredictionModel> _predictionStore = {};
  final Map<CountryType, List<String>> _vipStore = {};
  final Map<String, AdminVipItem> _vipStoreBySegment = {};

  PredictionRepository({required this.provider}) {
    // Fire-and-forget initial sync with backend if configured
    if (provider.apiService != null) {
      syncAllFromBackend();
    }
  }

  /// Syncs all predictions and VIP numbers from the backend API into the repository.
  Future<void> syncAllFromBackend() async {
    if (provider.apiService == null) return;
    try {
      final preds = await provider.fetchAllPredictions();
      for (final p in preds) {
        final key = p.segment ?? p.id;
        _predictionStore[key] = p;
        if (p.segment != null && p.segment!.isNotEmpty) {
          _predictionStore[p.segment!] = p;
        }
        if (p.id.isNotEmpty) {
          _predictionStore[p.id] = p;
        }
        if (p.id == 'mpt_malaysia') _predictionStore['mpt'] = p;
        if (p.id == 'daily_draw_malaysia') _predictionStore['daily_draw'] = p;
      }
      final vips = await provider.fetchVipNumbers();
      final seenSegments = <String>{};
      for (final v in vips) {
        final seg = v.segment ??
            (v.country.toLowerCase() == 'singapore'
                ? 'singapore_pools'
                : (v.country.toLowerCase() == 'india' ? 'kerala_dear' : 'mpt'));
        if (!seenSegments.contains(seg)) {
          seenSegments.add(seg);
          _vipStoreBySegment[seg] = v;
          if (_predictionStore.containsKey(seg)) {
            final current = _predictionStore[seg]!;
            final nextFocus = (v.todayFocus != null && v.todayFocus!.isNotEmpty)
                ? v.todayFocus
                : current.todayFocus;
            final nextDate = (current.date.isEmpty && v.date.trim().isNotEmpty)
                ? v.date.trim()
                : current.date;
            _predictionStore[seg] = current.copyWith(
              todayFocus: nextFocus,
              date: nextDate,
            );
          }
        }
      }
    } catch (_) {}
  }

  /// Fetches the newest prediction for a specific segment directly from the backend API.
  Future<PredictionModel?> fetchAndSyncPrediction(String segmentKey) async {
    if (provider.apiService == null) {
      return getPredictionBySegment(segmentKey);
    }
    final fetched = await provider.fetchPredictionBySegment(segmentKey);
    if (fetched != null) {
      _predictionStore[segmentKey] = fetched;
      if (fetched.segment != null && fetched.segment!.isNotEmpty) {
        _predictionStore[fetched.segment!] = fetched;
      }
      if (fetched.id.isNotEmpty) {
        _predictionStore[fetched.id] = fetched;
      }
      if (fetched.id == 'mpt_malaysia') _predictionStore['mpt'] = fetched;
      if (fetched.id == 'daily_draw_malaysia') _predictionStore['daily_draw'] = fetched;
      return fetched;
    }
    return getPredictionBySegment(segmentKey);
  }

  /// Fetches VIP numbers from backend and caches them.
  Future<List<AdminVipItem>> fetchVipNumbers({String? country}) async {
    if (provider.apiService == null) {
      return _vipStoreBySegment.values.toList();
    }
    final list = await provider.fetchVipNumbers(country: country);
    if (country == null || country.isEmpty) {
      _vipStoreBySegment.clear();
    }
    final seenSegments = <String>{};
    for (final v in list) {
      final seg = v.segment ??
          (v.country.toLowerCase() == 'singapore'
              ? 'singapore_pools'
              : (v.country.toLowerCase() == 'india' ? 'kerala_dear' : 'mpt'));
      if (!seenSegments.contains(seg)) {
        seenSegments.add(seg);
        _vipStoreBySegment[seg] = v;
        if (_predictionStore.containsKey(seg)) {
          final current = _predictionStore[seg]!;
          final nextFocus = (v.todayFocus != null && v.todayFocus!.isNotEmpty)
              ? v.todayFocus
              : current.todayFocus;
          final nextDate = (current.date.isEmpty && v.date.trim().isNotEmpty)
              ? v.date.trim()
              : current.date;
          _predictionStore[seg] = current.copyWith(
            todayFocus: nextFocus,
            date: nextDate,
          );
        }
      }
    }
    return list;
  }

  AdminVipItem? getVipItemForSegment(String segmentKey) =>
      _vipStoreBySegment[segmentKey];

  PredictionModel getMptPrediction() => getPredictionBySegment('mpt');

  PredictionModel getDailyDrawPrediction() => getPredictionBySegment('daily_draw');

  PredictionModel getEastMalaysiaPrediction() =>
      getPredictionBySegment('east_malaysia');

  PredictionModel getSingaporePoolPrediction() =>
      getPredictionBySegment('singapore_pools');

  PredictionModel getKeralaPrediction() => getPredictionBySegment('kerala_dear');

  PredictionModel getPredictionBySegment(String segmentKey) {
    if (_predictionStore.containsKey(segmentKey)) {
      return _predictionStore[segmentKey]!;
    }
    if (segmentKey == 'daily_draw' || segmentKey.contains('daily')) {
      return _predictionStore['daily_draw'] ?? PredictionModel.empty('daily_draw');
    }
    if (segmentKey == 'east_malaysia' ||
        segmentKey.contains('east') ||
        segmentKey.contains('sabah')) {
      return _predictionStore['east_malaysia'] ??
          PredictionModel.empty('east_malaysia');
    }
    if (segmentKey == 'singapore_pools' || segmentKey.contains('singapore')) {
      return _predictionStore['singapore_pools'] ??
          PredictionModel.empty('singapore_pools');
    }
    if (segmentKey == 'kerala_dear' ||
        segmentKey.contains('kerala') ||
        segmentKey.contains('india')) {
      return _predictionStore['kerala_dear'] ??
          PredictionModel.empty('kerala_dear');
    }
    return _predictionStore['mpt'] ?? PredictionModel.empty('mpt');
  }

  Future<PredictionModel> updatePrediction(PredictionModel updated) async {
    final key = updated.segment ?? updated.id;
    _predictionStore[key] = updated;
    if (updated.segment != null && updated.segment!.isNotEmpty) {
      _predictionStore[updated.segment!] = updated;
    }
    if (updated.id.isNotEmpty) {
      _predictionStore[updated.id] = updated;
    }
    if (updated.id == 'mpt_malaysia') _predictionStore['mpt'] = updated;
    if (updated.id == 'daily_draw_malaysia') _predictionStore['daily_draw'] = updated;
    return updated;
  }

  Map<String, PredictionModel> getAllPredictions() =>
      Map.unmodifiable(_predictionStore);

  Map<CountryType, List<String>> getVipNumbers() => Map.unmodifiable(_vipStore);

  void updateVipNumbers(CountryType country, List<String> numbers) {
    _vipStore[country] = List.from(numbers);
  }
}
