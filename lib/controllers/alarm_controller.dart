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
  static const historyKey = 'alarm_history';

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    _loadSettings();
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
    if(this.alarm.value && !alarm){
      stopSound();
    }
    this.alarm.value = alarm;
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



  Future<void> stopSound() => _audioPlayer.stop();
}


