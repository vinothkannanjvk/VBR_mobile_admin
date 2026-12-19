import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class NotificationModel {
  final String id;
  final String title;
  final String subtitle;
  final String time;
  final String date;
  final DateTime? receivedAtUtc;
  final bool isRead;
  final String audience;
  final IconData icon;
  final Color iconColor;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    this.date = 'Today',
    this.receivedAtUtc,
    this.isRead = false,
    this.audience = 'All Countries',
    required this.icon,
    required this.iconColor,
  });

  static const List<String> _monthAbbr = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const Map<String, int> _monthLookup = {
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  static ({Duration offset, String label})? timezoneForCountry(String? country) {
    final normalized = country?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty || normalized == 'all' || normalized == 'all countries') {
      return null;
    }
    if (normalized == 'india' || normalized == 'in' || normalized.contains('india')) {
      return (offset: const Duration(hours: 5, minutes: 30), label: 'IST');
    }
    if (normalized == 'malaysia' || normalized == 'my' || normalized.contains('malaysia')) {
      return (offset: const Duration(hours: 8), label: 'MYT');
    }
    if (normalized == 'singapore' || normalized == 'sg' || normalized.contains('singapore')) {
      return (offset: const Duration(hours: 8), label: 'SGT');
    }
    return null;
  }

  static DateTime? parseUtcTimestamp(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw.toUtc();
    if (raw is num) {
      final intVal = raw.toInt();
      if (intVal <= 0) return null;
      final ms = intVal > 1000000000000 ? intVal : intVal * 1000;
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    }

    final text = raw.toString().trim();
    if (text.isEmpty || text == '—' || text == '-') return null;

    // Numeric epoch string
    if (RegExp(r'^\d{10,13}$').hasMatch(text)) {
      final parsedInt = int.tryParse(text);
      if (parsedInt != null && parsedInt > 0) {
        final ms = parsedInt > 1000000000000 ? parsedInt : parsedInt * 1000;
        return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      }
    }

    // ISO-8601 date-time string (requires a time component so plain calendar dates stay literal)
    if (text.contains(':')) {
      final iso = DateTime.tryParse(text);
      if (iso != null) {
        if (iso.isUtc) return iso;
        return DateTime.utc(
          iso.year,
          iso.month,
          iso.day,
          iso.hour,
          iso.minute,
          iso.second,
          iso.millisecond,
          iso.microsecond,
        );
      }
    }

    // Backend formatted UTC string e.g. "19 Dec 2026, 06:09 am" or "19 Dec 2026, 18:09"
    final dmyMatch = RegExp(
      r'^(\d{1,2})\s+([A-Za-z]{3,9})\s+(\d{4})(?:,|\s+at)?\s+(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s*(am|pm))?(?:\s*(?:UTC|GMT))?$',
      caseSensitive: false,
    ).firstMatch(text);
    if (dmyMatch != null) {
      return _buildUtcFromMatchedParts(
        dayStr: dmyMatch.group(1)!,
        monthStr: dmyMatch.group(2)!,
        yearStr: dmyMatch.group(3)!,
        hourStr: dmyMatch.group(4)!,
        minuteStr: dmyMatch.group(5)!,
        secondStr: dmyMatch.group(6),
        meridiem: dmyMatch.group(7),
      );
    }

    // Month-first formatted UTC string e.g. "Dec 19, 2026, 06:09 am"
    final mdyMatch = RegExp(
      r'^([A-Za-z]{3,9})\s+(\d{1,2}),?\s+(\d{4})(?:,|\s+at)?\s+(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s*(am|pm))?(?:\s*(?:UTC|GMT))?$',
      caseSensitive: false,
    ).firstMatch(text);
    if (mdyMatch != null) {
      return _buildUtcFromMatchedParts(
        monthStr: mdyMatch.group(1)!,
        dayStr: mdyMatch.group(2)!,
        yearStr: mdyMatch.group(3)!,
        hourStr: mdyMatch.group(4)!,
        minuteStr: mdyMatch.group(5)!,
        secondStr: mdyMatch.group(6),
        meridiem: mdyMatch.group(7),
      );
    }

    return null;
  }

  static DateTime? _buildUtcFromMatchedParts({
    required String dayStr,
    required String monthStr,
    required String yearStr,
    required String hourStr,
    required String minuteStr,
    String? secondStr,
    String? meridiem,
  }) {
    final day = int.tryParse(dayStr);
    final month = _monthLookup[monthStr.toLowerCase()];
    final year = int.tryParse(yearStr);
    var hour = int.tryParse(hourStr);
    final minute = int.tryParse(minuteStr);
    final second = secondStr != null ? (int.tryParse(secondStr) ?? 0) : 0;

    if (day == null || month == null || year == null || hour == null || minute == null) {
      return null;
    }

    if (meridiem != null) {
      final lower = meridiem.toLowerCase();
      if (hour < 1 || hour > 12) return null;
      if (lower == 'am') {
        if (hour == 12) hour = 0;
      } else if (lower == 'pm') {
        if (hour != 12) hour += 12;
      }
    } else if (hour < 0 || hour > 23) {
      return null;
    }

    if (minute < 0 || minute > 59 || second < 0 || second > 59 || day < 1 || day > 31) {
      return null;
    }

    return DateTime.utc(year, month, day, hour, minute, second);
  }

  static ({String date, String time}) formatTimestampForCountry(
    DateTime utcTimestamp, {
    String? country,
    String? audience,
  }) {
    final utc = utcTimestamp.toUtc();
    final tz = timezoneForCountry(country) ?? timezoneForCountry(audience);
    final wall = tz != null ? utc.add(tz.offset) : utc.toLocal();

    final dayStr = wall.day.toString().padLeft(2, '0');
    final monthStr = _monthAbbr[wall.month - 1];
    final yearStr = wall.year.toString();
    final dateStr = '$dayStr $monthStr $yearStr';

    final period = wall.hour >= 12 ? 'PM' : 'AM';
    final hour12 = wall.hour % 12 == 0 ? 12 : wall.hour % 12;
    final hourStr = hour12.toString().padLeft(2, '0');
    final minuteStr = wall.minute.toString().padLeft(2, '0');
    final timeCore = '$hourStr:$minuteStr $period';
    final timeStr = tz != null ? '$timeCore ${tz.label}' : timeCore;

    return (date: dateStr, time: timeStr);
  }

  factory NotificationModel.fromJson(
    Map<String, dynamic> json, {
    String? country,
  }) {
    IconData icon = Icons.notifications_outlined;
    Color color = AppColors.goldPrimary;

    final titleLower = (json['title'] as String? ?? '').toLowerCase();
    if (titleLower.contains('prediction') || titleLower.contains('lightbulb')) {
      icon = Icons.lightbulb_outline;
      color = AppColors.goldLight;
    } else if (titleLower.contains('vip')) {
      icon = Icons.workspace_premium_outlined;
      color = AppColors.goldPrimary;
    } else if (titleLower.contains('follow') || titleLower.contains('fire')) {
      icon = Icons.local_fire_department_outlined;
      color = Colors.orangeAccent;
    }

    final audienceVal = (json['audience'] ?? 'All Countries').toString();
    final receivedUtc =
        parseUtcTimestamp(json['createdAt']) ??
        parseUtcTimestamp(json['created_at']) ??
        parseUtcTimestamp(json['receivedAt']) ??
        parseUtcTimestamp(json['received_at']) ??
        parseUtcTimestamp(json['timestamp']) ??
        parseUtcTimestamp(json['sentAt']) ??
        parseUtcTimestamp(json['sent_at']) ??
        parseUtcTimestamp(json['scheduledAt']) ??
        parseUtcTimestamp(json['scheduled_at']) ??
        parseUtcTimestamp(json['time']);

    String dateVal;
    String timeVal;
    if (receivedUtc != null) {
      final formatted = formatTimestampForCountry(
        receivedUtc,
        country: country,
        audience: audienceVal,
      );
      dateVal = formatted.date;
      timeVal = formatted.time;
    } else {
      dateVal = (json['date'] ?? json['receivedDate'] ?? json['sentAt'] ?? json['sent_at'] ?? json['time'] ?? 'Today').toString();
      timeVal = (json['time'] ?? json['sentAt'] ?? json['sent_at'] ?? 'Today').toString();
    }

    return NotificationModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? json['message'] ?? '').toString(),
      time: timeVal,
      date: dateVal,
      receivedAtUtc: receivedUtc,
      isRead: json['isRead'] as bool? ?? false,
      audience: audienceVal,
      icon: icon,
      iconColor: color,
    );
  }

  NotificationModel forCountry(String? country) {
    final utc = receivedAtUtc;
    if (utc == null) return this;
    final formatted = formatTimestampForCountry(
      utc,
      country: country,
      audience: audience,
    );
    if (formatted.date == date && formatted.time == time) return this;
    return copyWith(date: formatted.date, time: formatted.time);
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? time,
    String? date,
    DateTime? receivedAtUtc,
    bool? isRead,
    String? audience,
    IconData? icon,
    Color? iconColor,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
      date: date ?? this.date,
      receivedAtUtc: receivedAtUtc ?? this.receivedAtUtc,
      isRead: isRead ?? this.isRead,
      audience: audience ?? this.audience,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'message': subtitle,
        'time': time,
        'date': date,
        'receivedDate': date,
        if (receivedAtUtc != null) 'createdAt': receivedAtUtc!.toUtc().toIso8601String(),
        'isRead': isRead,
        'audience': audience,
      };
}
