import 'package:intl/intl.dart';

class AlarmModel {
  final String id;
  final String name;
  final bool status;
  final String? imageUrl; // Added based on your JSON
  final List<DeviceToken> deviceTokens;
  final DateTime createdAt;
  final DateTime updatedAt;

  AlarmModel({
    required this.id,
    required this.name,
    required this.status,
    this.imageUrl,
    required this.deviceTokens,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AlarmModel.fromJson(Map<String, dynamic> json) {
    return AlarmModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      status: json['status'] ?? false,
      imageUrl: json['image'], // Parsing the new image field
      deviceTokens: (json['deviceTokens'] as List?)
          ?.map((e) => DeviceToken.fromJson(e))
          .toList() ??
          [],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class DeviceToken {
  final String token;
  final String platform;
  final DateTime createdAt;

  DeviceToken({
    required this.token,
    required this.platform,
    required this.createdAt,
  });

  factory DeviceToken.fromJson(Map<String, dynamic> json) {
    return DeviceToken(
      token: json['token'] ?? '',
      platform: json['platform'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class AlertHistoryModel {
  final String id;
  final String title;
  final String body;
  final String? imageUrl; // Added to store image in history
  final DateTime timestamp;
  final bool wasAcknowledged;
  final Map<String, dynamic>? additionalData;

  AlertHistoryModel({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
    required this.timestamp,
    this.wasAcknowledged = false,
    this.additionalData,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'timestamp': timestamp.toIso8601String(),
      'wasAcknowledged': wasAcknowledged,
      'additionalData': additionalData,
    };
  }

  factory AlertHistoryModel.fromJson(Map<String, dynamic> json) {
    return AlertHistoryModel(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Security Alert',
      body: json['body'] ?? 'Intruder detected',
      imageUrl: json['imageUrl'],
      timestamp: DateTime.parse(json['timestamp']),
      wasAcknowledged: json['wasAcknowledged'] ?? false,
      additionalData: json['additionalData'],
    );
  }

  // Helpers for UI
  String get formattedDate => DateFormat('MMM dd, yyyy').format(timestamp);
  String get formattedTime => DateFormat('hh:mm a').format(timestamp);

  String get timeAgo {
    final difference = DateTime.now().difference(timestamp);
    if (difference.inDays > 0) return '${difference.inDays} day(s) ago';
    if (difference.inHours > 0) return '${difference.inHours} hour(s) ago';
    if (difference.inMinutes > 0) return '${difference.inMinutes} min(s) ago';
    return 'Just now';
  }
}