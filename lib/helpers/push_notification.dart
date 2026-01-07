import 'dart:convert';
import 'dart:ui';

import 'package:alarm/routes/routes.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzData;


import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzData;

import 'dart:io';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzData;

/// ⚠️ Background Handler: Must be outside the class and marked @pragma
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("🌙 Background Message: ${message.messageId}");

}

class NotificationService {
  // Singleton Pattern
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  // Channel IDs
  static const String channelAlarm = 'alarm_channel';
  static const String channelGeneral = 'general_channel';


  Future<void> _saveNotificationToHistory(String? title, String? body, String? imageUrl, String type) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Get existing history
    List<String> history = prefs.getStringList('alarm_history') ?? [];

    // 2. Create new entry
    Map<String, dynamic> newEntry = {
      'title': title ?? 'No Title',
      'body': body ?? 'No Details',
      'image': imageUrl ?? '',
      'type': type,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // 3. Add to list (Insert at beginning so newest is top)
    history.insert(0, jsonEncode(newEntry));

    // Optional: Limit history to last 50 items to save space
    if (history.length > 50) {
      history = history.sublist(0, 50);
    }

    // 4. Save back to prefs
    await prefs.setStringList('alarm_history', history);
    print("💾 Notification saved to history");
  }

  /// Initialize everything
  Future<void> initialize() async {
    tzData.initializeTimeZones();

    // 1. Setup Local Notification Settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // 2. Create Channels (Crucial for Android Sounds)
    await _createNotificationChannels();

    // 3. Initialize Push Notifications (FCM)
    await _initPushNotifications();
  }

  Future<void> _initPushNotifications() async {
    // A. Request Permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true, badge: true, sound: true, provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Push Permission Granted');

      // B. Background Handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // C. Foreground Handler (App is OPEN)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("☀️ Foreground Message: ${message.notification?.title}");

        // We manually show the notification to ensure sound plays while app is open
        showRemoteNotification(message);
      });

      // D. Opened App Handler
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print("👆 Notification Clicked (Background): ${message.data}");
        _handleNavigation(message.data);
      });

    } else {
      print('❌ Push Permission Denied');
    }
  }

  /// Create Channels with Custom Sounds
  Future<void> _createNotificationChannels() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    // Channel 1: LOUD ALARM
    const alarmChannel = AndroidNotificationChannel(
      channelAlarm,
      'Alarm Notifications',
      description: 'Critical alerts with loud sound',
      importance: Importance.max, // MAX importance pops up on screen
      playSound: true,
      sound: RawResourceAndroidNotificationSound('alarm_sound'), // file name in res/raw without extension
    );

    // Channel 2: General Social
    const generalChannel = AndroidNotificationChannel(
      channelGeneral,
      'General Notifications',
      description: 'Social interactions and system alerts',
      importance: Importance.defaultImportance,
      playSound: true,
    );

    await androidPlugin?.createNotificationChannel(alarmChannel);
    await androidPlugin?.createNotificationChannel(generalChannel);
  }

  /// Helper: Download Image
  Future<String> _downloadAndSaveFile(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final http.Response response = await http.get(Uri.parse(url));
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

  /// Show Notification (Foreground Manual Trigger)
  Future<void> showRemoteNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    Map<String, dynamic> data = message.data;

    if (notification == null) return;

    // 1. Determine Image
    // Check standard FCM image field, then data payload
    String? imageUrl = android?.imageUrl ?? data['image'] ?? data['imageUrl'];
    String type = data['type'] ?? 'general';

    await _saveNotificationToHistory(notification.title, notification.body, imageUrl, type);


    BigPictureStyleInformation? bigPictureStyleInformation;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        final String bigPicturePath = await _downloadAndSaveFile(imageUrl, 'bigPicture.jpg');
        bigPictureStyleInformation = BigPictureStyleInformation(
          FilePathAndroidBitmap(bigPicturePath),
          largeIcon: FilePathAndroidBitmap(bigPicturePath),
          contentTitle: notification.title,
          summaryText: notification.body,
        );
      } catch (e) {
        print("⚠️ Image download failed: $e");
      }
    }

    // 2. Determine Channel (Alarm vs General)
    // You can set a logic here. E.g. check if title contains "Alarm" or data has type "alarm"
    bool isAlarm = notification.title?.toLowerCase().contains("alarm") ?? false;
    // OR check data payload:
    if (data['type'] == 'alarm') isAlarm = true;




    // 3. Build Details
    final androidDetails = AndroidNotificationDetails(
      isAlarm ? channelAlarm : channelGeneral,
      isAlarm ? 'Alarm Notifications' : 'General Notifications',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFFFF0000), // Red for visibility
      styleInformation: bigPictureStyleInformation,
      // Sound for Foreground
      sound: isAlarm ? const RawResourceAndroidNotificationSound('alarm_sound') : null,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      sound: 'alarm_sound.mp3', // iOS needs extension
      presentSound: true,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    // 4. Show
    await _notifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: data.toString(),
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      print('👆 Notification Tapped (Foreground): ${response.payload}');
      Get.toNamed(AppRoutes.homeScreen);
    }
  }

  void _handleNavigation(Map<String, dynamic> data) {
    // Navigate based on your API response structure
    if (data.containsKey('type')) {
      // Logic...
    }
  }
}