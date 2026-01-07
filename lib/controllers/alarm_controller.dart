import 'dart:convert';
import 'dart:io';

import 'package:alarm/data/repo/alarm_repo.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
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




class AlarmController extends GetxController {
  final AlarmRepo alarmRepo;
  final SharedPreferences prefs;
  final AudioPlayer _audioPlayer = AudioPlayer();

  AlarmController({
    required this.alarmRepo,
    required this.prefs,
  });

  // Reactive state
  RxBool flash = false.obs;
  RxBool vibrate = false.obs;
  RxBool alarm = false.obs;
  final isLoading = false.obs;

  final alarmData = Rxn<AlarmModel>();
  final alertHistory = <AlertHistoryModel>[].obs;
  RxBool deviceTokenAdded = false.obs;
  static const _historyKey = 'alert_history';

  @override
  void onReady() {
    super.onReady();
    _loadSettings();
    _loadHistory();
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }



  Future<void> saveDeviceToken(String fcmToken) async {
    final platform = Platform.isAndroid ? 'android' : 'ios';
    final tokenModel = DeviceTokenModel(token: fcmToken, platform: platform);

    try {
      final res = await alarmRepo.addDeviceToken(tokenModel);
      print('✅ Device token added: ${res.code} | ${res.message}');
      deviceTokenAdded.value = res.code == '00';
    } catch (e) {
      print('❌ Error adding device token: $e');
    }
  }


  void updateAlertSettings({
    required bool flash,
    required bool vibrate,
    required bool alarm,
  }) {
    this.flash.value = flash;
    this.vibrate.value = vibrate;
    this.alarm.value = alarm;
  }



  void _loadHistory() {
    final raw = prefs.getString(_historyKey);
    if (raw == null) return;

    try {
      final List list = jsonDecode(raw);
      alertHistory.assignAll(
        list.map((e) => AlertHistoryModel.fromJson(e)).toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp)),
      );
    } catch (_) {}
  }

  Future<void> addAlert({
    required String title,
    required String body,
    String? imageUrl,
    Map<String, dynamic>? data,
  }) async {

    if (alertHistory.isNotEmpty &&
        DateTime.now()
            .difference(alertHistory.first.timestamp)
            .inSeconds <
            2) return;

    alertHistory.insert(
      0,
      AlertHistoryModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        imageUrl: imageUrl,
        timestamp: DateTime.now(),
        additionalData: data,
      ),
    );

    if (alertHistory.length > 50) {
      alertHistory.removeLast();
    }

    await _persistHistory();
  }

  Future<void> _persistHistory() async {
    await prefs.setString(
      _historyKey,
      jsonEncode(alertHistory.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clearHistory() async {
    alertHistory.clear();
    await prefs.remove(_historyKey);
  }

  /* ================= SETTINGS ================= */

  void _loadSettings() {
    flash.value = prefs.getBool('flash_enabled') ?? true;
    vibrate.value = prefs.getBool('vibrate_enabled') ?? true;
    alarm.value = prefs.getBool('alarm_enabled') ?? true;
  }

  Future<void> saveSettings() async {
    await prefs.setBool('flash_enabled', flash.value);
    await prefs.setBool('vibrate_enabled', vibrate.value);
    await prefs.setBool('alarm_enabled', alarm.value);
  }

  /* ================= HARDWARE ================= */

  Future<void> triggerAlert() async {
    if (flash.value) _flash();
    if (vibrate.value) _vibrate();
    if (alarm.value) _playSound();
  }

  Future<void> _flash() async {
    if (!await TorchLight.isTorchAvailable()) return;

    for (int i = 0; i < 3; i++) {
      await TorchLight.enableTorch();
      await Future.delayed(const Duration(milliseconds: 250));
      await TorchLight.disableTorch();
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  void _vibrate() {
    Vibration.vibrate(pattern: [0, 500, 200, 500]);
  }

  Future<void> _playSound() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('sounds/alarm.mp3'));
  }

  Future<void> stopSound() => _audioPlayer.stop();
}


