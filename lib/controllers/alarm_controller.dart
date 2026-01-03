import 'dart:convert';
import 'dart:io';

import 'package:alarm/data/repo/alarm_repo.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:torch_light/torch_light.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';


import '../helpers/push_notification.dart';
import '../models/app_models.dart';
import '../routes/routes.dart';
import '../utils/app_constants.dart';

import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:torch_light/torch_light.dart';


class AlarmController extends GetxController {
  // Dependencies
  final AlarmRepo alarmRepo; // Assuming you have this defined elsewhere
  final SharedPreferences sharedPreferences = Get.find<SharedPreferences>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  AlarmController({required this.alarmRepo});

  // State
  var flash = false;
  var vibrate = false;
  var alarm = false;
  var isLoading = false.obs;

  // Data
  var alarmData = Rxn<AlarmModel>();
  var alertHistory = <AlertHistoryModel>[].obs;

  static const String _alertHistoryKey = 'alert_history';

  @override
  void onInit() {
    super.onInit();
    _loadAlertSettings();
    _loadAlertHistory();

    // Initialize Notification Service
    NotificationService.initialize();

    // Get initial data
    saveDeviceToken(AppConstants.ALARM_ID);
    fetchAlarm();
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }

  // ==========================
  // API & DATA HANDLING
  // ==========================

  Future<void> fetchAlarm() async {
    isLoading.value = true;
    try {
      final response = await alarmRepo.getAlarmById(AppConstants.ALARM_ID);

      if (response.statusCode == 200 && response.body['code'] == '00') {
        final data = response.body['data'];
        // This will now parse the 'image' field thanks to updated Model
        alarmData.value = AlarmModel.fromJson(data);
        print('✅ Alarm Fetched. Image: ${alarmData.value?.imageUrl}');
      }
    } catch (e) {
      print('❌ Error fetching alarm: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveDeviceToken(String alarmId) async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      const String platform = 'android';

      if (token != null && token.isNotEmpty) {
        // The documentation showed: { "token": "...", "platform": "..." }
        final Map<String, dynamic> body = {
          "token": token,
          "platform": platform,
        };

        final String endpoint = '/v1/alarm/$alarmId/device-token';

        print('🚀 Body being sent: ${jsonEncode(body)}');
        print('🚀 Attempting PUT: $endpoint');

        final response = await alarmRepo.putDeviceToken(endpoint, body);

        if (response.statusCode == 200) {
          print('✅ Device token registered successfully');
        } else if (response.statusCode == 409) {
          print('ℹ️ Token already registered.');
        } else if (response.statusCode == 400) {
          print('❌ 400 Error: Server rejected the format. Body was: ${response.body}');
        } else {
          print('❌ Error ${response.statusCode}: ${response.body}');
        }
      }
    } catch (e) {
      print('❌ Exception in saveDeviceToken: $e');
    }
  }

  // ==========================
  // HISTORY MANAGEMENT
  // ==========================

  void _loadAlertHistory() {
    final historyJson = sharedPreferences.getString(_alertHistoryKey);
    if (historyJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(historyJson);
        alertHistory.value = decoded
            .map((item) => AlertHistoryModel.fromJson(item))
            .toList();
        alertHistory.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      } catch (e) {
        print('Error parsing history: $e');
      }
    }
  }

  Future<void> addAlertToHistory({
    required String title,
    required String body,
    String? imageUrl,
    Map<String, dynamic>? additionalData,
  }) async {
    if (alertHistory.isNotEmpty) {
      final lastAlert = alertHistory.first;
      final difference = DateTime.now().difference(lastAlert.timestamp).inSeconds;
      if (difference < 2 && lastAlert.title == title) {
        print("🚫 Duplicate alert ignored");
        return;
      }
    }

    final newAlert = AlertHistoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
      additionalData: additionalData,
    );

    // Keep max 50 items
    if (alertHistory.length > 50) {
      alertHistory.value = alertHistory.sublist(0, 50);
    }

    await _saveHistoryToPrefs();
  }

  Future<void> _saveHistoryToPrefs() async {
    final encoded = jsonEncode(alertHistory.map((e) => e.toJson()).toList());
    await sharedPreferences.setString(_alertHistoryKey, encoded);
  }

  Future<void> clearHistory() async {
    alertHistory.clear();
    await sharedPreferences.remove(_alertHistoryKey);
  }

  // ==========================
  // HARDWARE TRIGGERS
  // ==========================

  Future<void> handleIncomingAlert() async {
    // Only trigger if settings are enabled
    if (flash) _triggerFlash();
    if (vibrate) _triggerVibration();
    if (alarm) _playAlarmSound();
  }

  void _loadAlertSettings() {
    flash = sharedPreferences.getBool('flash_enabled') ?? true;
    vibrate = sharedPreferences.getBool('vibrate_enabled') ?? true;
    alarm = sharedPreferences.getBool('alarm_enabled') ?? true;
  }

  Future<void> saveAlertSettings({required bool f, required bool v, required bool a}) async {
    flash = f; vibrate = v; alarm = a;
    await sharedPreferences.setBool('flash_enabled', f);
    await sharedPreferences.setBool('vibrate_enabled', v);
    await sharedPreferences.setBool('alarm_enabled', a);
    update();
  }

  Future<void> _triggerFlash() async {
    try {
      for (int i = 0; i < 3; i++) {
        await TorchLight.enableTorch();
        await Future.delayed(const Duration(milliseconds: 300));
        await TorchLight.disableTorch();
        await Future.delayed(const Duration(milliseconds: 200));
      }
    } catch (e) { print('Flash Error: $e'); }
  }

  Future<void> _triggerVibration() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 500, 200, 500]);
    }
  }

  Future<void> _playAlarmSound() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('sounds/alarm.mp3'));
    } catch (e) { print('Audio Error: $e'); }
  }

  Future<void> stopAlarmSound() async {
    await _audioPlayer.stop();
  }
}


