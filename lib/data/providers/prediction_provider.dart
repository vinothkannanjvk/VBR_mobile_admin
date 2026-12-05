import '../../core/constants/api_constants.dart';
import '../../core/services/api_service.dart';
import '../../core/widgets/country_flag.dart';
import '../models/admin_model.dart';
import '../models/prediction_model.dart';

class PredictionProvider {
  final IApiService? apiService;

  PredictionProvider({this.apiService});

  /// Asynchronously fetches all published predictions from the backend API.
  Future<List<PredictionModel>> fetchAllPredictions() async {
    if (apiService == null) return [];
    final res = await apiService!.getRequest(ApiConstants.predictionsEndpoint);
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load predictions (${res.statusCode ?? 'network error'})');
    }
    final list = ApiService.unwrapList(res.body);
    return list
        .map((e) => PredictionModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Asynchronously fetches a single segment prediction from the backend API.
  Future<PredictionModel?> fetchPredictionBySegment(String segment) async {
    if (apiService == null) return null;
    final res = await apiService!.getRequest('${ApiConstants.predictionsEndpoint}/$segment');
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load predictions (${res.statusCode ?? 'network error'})');
    }
    final unwrapped = ApiService.unwrapData(res.body);
    if (unwrapped is Map && unwrapped.isNotEmpty) {
      return PredictionModel.fromJson(Map<String, dynamic>.from(unwrapped));
    }
    return PredictionModel.empty(segment);
  }

  /// Asynchronously fetches VIP numbers from the backend API.
  Future<List<AdminVipItem>> fetchVipNumbers({String? country}) async {
    if (apiService == null) return [];
    final res = await apiService!.getRequest(
      ApiConstants.vipNumbersEndpoint,
      query: country != null ? {'country': country} : null,
    );
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load VIP numbers (${res.statusCode ?? 'network error'})');
    }
    final list = ApiService.unwrapList(res.body);
    return list
        .map((e) => AdminVipItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // Empty structural placeholders (no hardcoded business data)
  PredictionModel getMptPrediction() => PredictionModel.empty('mpt');

  PredictionModel getDailyDrawPrediction() => PredictionModel.empty('daily_draw');

  PredictionModel getEastMalaysiaPrediction() => PredictionModel.empty('east_malaysia');

  PredictionModel getSingaporePoolPrediction() => PredictionModel.empty('singapore_pools');

  PredictionModel getKeralaPrediction() => PredictionModel.empty('kerala_dear');

  Map<CountryType, List<String>> getVipNumbers() => const {};
}
