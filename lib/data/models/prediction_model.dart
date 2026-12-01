import '../../core/widgets/country_flag.dart';

class PredictionModel {
  final String id;
  final String? segment;
  final CountryType country;
  final String countryName;
  final String date;
  final List<String> baseNumbers;
  final String todayFocus;
  final String? focusLabel;
  final String? extra3D;
  final List<String>? abcNumbers;
  final List<String>? numbers4D;
  final List<String>? numbers3D;
  final String status;

  const PredictionModel({
    required this.id,
    this.segment,
    required this.country,
    required this.countryName,
    required this.date,
    required this.baseNumbers,
    required this.todayFocus,
    this.focusLabel,
    this.extra3D,
    this.abcNumbers,
    this.numbers4D,
    this.numbers3D,
    this.status = 'Published',
  });

  PredictionModel copyWith({
    String? id,
    String? segment,
    CountryType? country,
    String? countryName,
    String? date,
    List<String>? baseNumbers,
    String? todayFocus,
    String? focusLabel,
    String? extra3D,
    List<String>? abcNumbers,
    List<String>? numbers4D,
    List<String>? numbers3D,
    String? status,
  }) {
    return PredictionModel(
      id: id ?? this.id,
      segment: segment ?? this.segment,
      country: country ?? this.country,
      countryName: countryName ?? this.countryName,
      date: date ?? this.date,
      baseNumbers: baseNumbers ?? this.baseNumbers,
      todayFocus: todayFocus ?? this.todayFocus,
      focusLabel: focusLabel ?? this.focusLabel,
      extra3D: extra3D ?? this.extra3D,
      abcNumbers: abcNumbers ?? this.abcNumbers,
      numbers4D: numbers4D ?? this.numbers4D,
      numbers3D: numbers3D ?? this.numbers3D,
      status: status ?? this.status,
    );
  }

  factory PredictionModel.empty(String segmentKey) {
    final key = segmentKey.toLowerCase();
    CountryType country = CountryType.malaysia;
    String countryName = 'Malaysia';
    String id = 'mpt_malaysia';
    String segment = 'mpt';
    String focusLabel = 'MPT';

    if (key.contains('singapore')) {
      country = CountryType.singapore;
      countryName = 'Singapore Pools';
      id = 'singapore_pools';
      segment = 'singapore_pools';
      focusLabel = 'Singapore Pools';
    } else if (key.contains('kerala') || key.contains('india')) {
      country = CountryType.india;
      countryName = 'India';
      id = 'kerala_dear';
      segment = 'kerala_dear';
      focusLabel = 'Kerala Dear';
    } else if (key.contains('daily')) {
      id = 'daily_draw_malaysia';
      segment = 'daily_draw';
      focusLabel = 'GD / 9L';
    } else if (key.contains('east') || key.contains('sabah')) {
      id = 'east_malaysia';
      segment = 'east_malaysia';
      focusLabel = 'Sabah / Sarawak / Sandakan';
    }

    return PredictionModel(
      id: id,
      segment: segment,
      country: country,
      countryName: countryName,
      date: '',
      baseNumbers: const [],
      todayFocus: '',
      focusLabel: focusLabel,
      numbers3D: const [],
      abcNumbers: const [],
      numbers4D: const [],
      status: 'Pending',
    );
  }

  factory PredictionModel.fromJson(Map<String, dynamic> json) {
    CountryType countryType = CountryType.malaysia;
    final c = (json['country'] as String? ?? '').toLowerCase();
    if (c.contains('singapore')) {
      countryType = CountryType.singapore;
    } else if (c.contains('india')) {
      countryType = CountryType.india;
    } else {
      countryType = CountryType.values.firstWhere(
        (e) => e.name.toLowerCase() == c,
        orElse: () => CountryType.malaysia,
      );
    }

    final rawBaseNumbers = (json['baseNumbers'] ?? json['base_numbers'] ?? json['basenumbers']) as List<dynamic>? ?? [];
    List<String> baseNumbers = rawBaseNumbers.map((e) => e.toString()).toList();
    final raw4D = (json['numbers4D'] ?? json['numbers_4d'] ?? json['numbers4d']) as List<dynamic>?;
    if (baseNumbers.isEmpty && raw4D != null) {
      baseNumbers = raw4D.map((e) => e.toString()).toList();
    }

    final raw3D = (json['numbers3D'] ?? json['numbers_3d'] ?? json['numbers3d']) as List<dynamic>?;
    final rawAbc = (json['abcNumbers'] ?? json['abc_numbers'] ?? json['abcnumbers']) as List<dynamic>?;
    final rawExtra3DVal = (json['extra3D'] ?? json['extra_3d'] ?? json['extra3d'])?.toString().trim();

    List<String>? parsedNumbers3D;
    if (raw3D != null && raw3D.isNotEmpty) {
      parsedNumbers3D = raw3D.map((e) => e.toString()).toList();
    } else if (rawAbc != null && rawAbc.isNotEmpty) {
      parsedNumbers3D = rawAbc.map((e) => e.toString()).toList();
    } else if (rawExtra3DVal != null && rawExtra3DVal.isNotEmpty) {
      parsedNumbers3D = [rawExtra3DVal];
    }

    List<String>? parsedAbcNumbers;
    if (rawAbc != null && rawAbc.isNotEmpty) {
      parsedAbcNumbers = rawAbc.map((e) => e.toString()).toList();
    } else if (parsedNumbers3D != null && parsedNumbers3D.isNotEmpty) {
      parsedAbcNumbers = List<String>.from(parsedNumbers3D);
    }

    List<String>? parsedNumbers4D;
    if (raw4D != null && raw4D.isNotEmpty) {
      parsedNumbers4D = raw4D.map((e) => e.toString()).toList();
    } else if (baseNumbers.isNotEmpty) {
      parsedNumbers4D = List<String>.from(baseNumbers);
    }

    final extra3D = (rawExtra3DVal != null && rawExtra3DVal.isNotEmpty)
        ? rawExtra3DVal
        : (parsedNumbers3D != null && parsedNumbers3D.isNotEmpty ? parsedNumbers3D.first : null);

    return PredictionModel(
      id: json['id']?.toString() ?? '',
      segment: (json['segment'] ?? json['segment_id'])?.toString(),
      country: countryType,
      countryName: (json['countryName'] ?? json['country_name'])?.toString() ?? 'Malaysia',
      date: (json['date'] ?? json['draw_date'] ?? json['drawDate'])?.toString() ?? '',
      baseNumbers: baseNumbers,
      todayFocus: (json['todayFocus'] ?? json['today_focus'])?.toString() ?? '',
      focusLabel: (json['focusLabel'] ?? json['focus_label'])?.toString(),
      extra3D: extra3D,
      abcNumbers: parsedAbcNumbers,
      numbers4D: parsedNumbers4D,
      numbers3D: parsedNumbers3D,
      status: json['status']?.toString() ?? 'Published',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'segment': segment,
      'country': country.name,
      'countryName': countryName,
      'date': date,
      'baseNumbers': baseNumbers,
      'todayFocus': todayFocus,
      'focusLabel': focusLabel,
      'extra3D': extra3D ?? (numbers3D != null && numbers3D!.isNotEmpty ? numbers3D!.first : null),
      'abcNumbers': abcNumbers ?? numbers3D,
      'numbers4D': numbers4D ?? baseNumbers,
      'numbers3D': numbers3D ?? abcNumbers,
      'status': status,
    };
  }
}

