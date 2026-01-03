
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';


import 'dart:convert';

import '../controllers/alarm_controller.dart';



AlarmController alarmController = Get.find();

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    const androidChannel = AndroidNotificationChannel(
      'high_importance_channel',
      'Security Alerts',
      description: 'Notifications for security alarms',
      importance: Importance.max, // High priority for sound
      playSound: true,
      enableVibration: true,
    );

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    await _localNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.actionId == 'stop_alarm') {
          if (Get.isRegistered<AlarmController>()) {
            Get.find<AlarmController>().stopAlarmSound();
          }
        }
      },
    );

    // Foreground listener
    FirebaseMessaging.onMessage.listen((message) {
      print('📩 Foreground Message Received');
      _processIncomingMessage(message, isForeground: true);
    });

    // Background listener setup is handled in main.dart
  }

  // Unified processor for both Foreground and Background
  static Future<void> _processIncomingMessage(RemoteMessage message, {required bool isForeground}) async {
    final notification = message.notification;
    final data = message.data;
    String? imageUrl = data['image'] ?? notification?.android?.imageUrl;

    // 1. Show the local notification so we get the "Stop Alarm" button and sound
    await _showLocalNotification(message, imageUrl);

    // 2. Only trigger hardware/history if the app is active (Foreground)
    // For Background, hardware triggers (Flash/Sound) are limited by Android OS
    if (isForeground && Get.isRegistered<AlarmController>()) {
      final controller = Get.find<AlarmController>();

      await controller.addAlertToHistory(
        title: notification?.title ?? 'Security Alert',
        body: notification?.body ?? 'Intruder detected',
        imageUrl: imageUrl,
        additionalData: data,
      );

      controller.handleIncomingAlert();
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message, String? imageUrl) async {
    final notification = message.notification;

    // ... (Keep your existing _downloadAndSaveFile and bigPictureStyle logic here) ...

    final androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'Security Alerts',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      // To play the sound even in background, ensure the channel ID matches the one created in initialize()
      ticker: 'ticker',
    );

    await _localNotificationsPlugin.show(
      notification.hashCode,
      notification?.title ?? 'Security Alert',
      notification?.body ?? 'Intruder detected',
      NotificationDetails(android: androidDetails),
      payload: jsonEncode(message.data),
    );
  }

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    // THIS IS WHAT RUNS WHEN APP IS CLOSED
    print("📨 Handling Background Message: ${message.messageId}");

    // We manually trigger the local notification so the sound plays
    // Note: We cannot easily access Get.find() here because the main app isn't running
    // but the system will play the 'high_importance_channel' sound.
    await _showLocalNotification(message, message.data['image']);
  }
}