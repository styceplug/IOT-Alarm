import 'package:alarm/controllers/alarm_controller.dart';
import 'package:alarm/utils/app_constants.dart';
import 'package:alarm/utils/colors.dart';
import 'package:alarm/utils/dimensions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../routes/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  AppController appController = Get.find<AppController>();
  AlarmController alarmController = Get.find<AlarmController>();


  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initializeApp();
    });
    Future.delayed(const Duration(seconds: 3), () {
      Get.toNamed(AppRoutes.onboardingScreen);
    });
    super.initState();
  }
  void initializeApp() async {
    appController.initializeApp();
    final fcmToken = await FirebaseMessaging.instance.getToken();
    print('FCM Token: $fcmToken');
    if (fcmToken != null) {
      await alarmController.saveDeviceToken(fcmToken);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.width20,
          vertical: Dimensions.height20,
        ),
        color: AppColors.primary5,
        height: Dimensions.screenHeight,
        width: Dimensions.screenWidth,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppConstants.getPngAsset('protection'),
              height: Dimensions.height100 * 2,
              width: Dimensions.width100 * 2,
            ),
            SizedBox(height: Dimensions.height20),
            Text(
              'Smart Alarm System',
              style: TextStyle(
                fontSize: Dimensions.font20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
