class MonthlyFollowModel {
  final String date;
  final String number;

  const MonthlyFollowModel({
    required this.date,
    required this.number,
  });

  factory MonthlyFollowModel.fromJson(Map<String, dynamic> json) {
    return MonthlyFollowModel(
      date: json['date'] as String? ?? '',
      number: json['number'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'number': number,
      };
}
