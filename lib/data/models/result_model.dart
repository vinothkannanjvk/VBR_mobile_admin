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
    final rawCountry = (json['countryType'] ?? json['country'] ?? '').toString().toLowerCase();
    final countryType = rawCountry.contains('singapore')
        ? CountryType.singapore
        : (rawCountry.contains('india') || rawCountry.contains('kerala')
            ? CountryType.india
            : CountryType.malaysia);

    return ResultModel(
      id: json['id']?.toString() ?? '',
      country: countryType,
      title: json['title']?.toString() ?? '',
      date: (json['date'] ?? json['drawDate'] ?? json['draw_date'])?.toString() ?? '',
      prize: json['prize']?.toString() ?? '',
      filterCategory: (json['filterCategory'] ?? json['country'])?.toString(),
      status: json['status']?.toString(),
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

