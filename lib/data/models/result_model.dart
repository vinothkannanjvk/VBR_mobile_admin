import 'package:flutter/material.dart';
import '../../core/widgets/country_flag.dart';

class ResultModel {
  final String id;
  final CountryType country;
  final String title;
  final String date;
  final String prize;
  final String? filterCategory;
  final String? status;
  final Color? statusColor;

  const ResultModel({
    required this.id,
    required this.country,
    required this.title,
    required this.date,
    required this.prize,
    this.filterCategory,
    this.status,
    this.statusColor,
  });

  factory ResultModel.fromJson(Map<String, dynamic> json) {
    return ResultModel(
      id: json['id'] ?? '',
      country: CountryType.values.firstWhere(
        (e) => e.name == json['country'],
        orElse: () => CountryType.malaysia,
      ),
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      prize: json['prize'] ?? '',
      filterCategory: json['filterCategory'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'country': country.name,
      'title': title,
      'date': date,
      'prize': prize,
      'filterCategory': filterCategory,
      'status': status,
    };
  }
}

