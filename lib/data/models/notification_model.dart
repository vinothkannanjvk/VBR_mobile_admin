import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class NotificationModel {
  final String id;
  final String title;
  final String subtitle;
  final String time;
  final String date;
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
    this.isRead = false,
    this.audience = 'All Countries',
    required this.icon,
    required this.iconColor,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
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

    final dateVal = (json['date'] ?? json['receivedDate'] ?? json['sentAt'] ?? json['sent_at'] ?? json['time'] ?? 'Today').toString();
    final timeVal = (json['time'] ?? json['sentAt'] ?? json['sent_at'] ?? 'Today').toString();

    return NotificationModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? json['message'] ?? '').toString(),
      time: timeVal,
      date: dateVal,
      isRead: json['isRead'] as bool? ?? false,
      audience: (json['audience'] ?? 'All Countries').toString(),
      icon: icon,
      iconColor: color,
    );
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? time,
    String? date,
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
        'isRead': isRead,
        'audience': audience,
      };
}
