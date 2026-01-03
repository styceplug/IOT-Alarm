import 'package:alarm/controllers/alarm_controller.dart';
import 'package:alarm/routes/routes.dart';
import 'package:alarm/utils/colors.dart';
import 'package:alarm/utils/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/app_constants.dart';
import '../../../widgets/custom_appbar.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  late AlarmController alarmController;

  @override
  void initState() {
    super.initState();
    alarmController = Get.find<AlarmController>();
  }

  Future<void> switchFlash() async {
    await alarmController.saveAlertSettings(
      f: !alarmController.flash,
      v: alarmController.vibrate,
      a: alarmController.alarm,
    );
    setState(() {});
  }

  Future<void> switchVibrate() async {
    await alarmController.saveAlertSettings(
      f: alarmController.flash,
      v: !alarmController.vibrate,
      a: alarmController.alarm,
    );
    setState(() {});
  }

  Future<void> switchAlarm() async {
    await alarmController.saveAlertSettings(
      f: alarmController.flash,
      v: alarmController.vibrate,
      a: !alarmController.alarm,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary2,
      appBar: CustomAppbar(
        title: 'A L A R M',
        titleColor: Colors.white,
        backgroundColor: AppColors.primary5,
        actionIcon: InkWell(
          onTap: () {
            Get.toNamed(AppRoutes.alarmHistoryScreen);
          },
          child: Icon(Icons.history, color: Colors.white),
        ),
      ),
      body: Container(
        height: Dimensions.screenHeight,
        width: Dimensions.screenWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.width20,
          vertical: Dimensions.height20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.vibration, color: AppColors.primary5),
            SizedBox(height: Dimensions.height20),
            Text(
              'Protect your properties from intruders by turning on the notifications for your device',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: Dimensions.font14,
                fontWeight: FontWeight.w300,
              ),
            ),
            SizedBox(height: Dimensions.height50 * 1.5),
            InkWell(
              onTap: switchAlarm,
              enableFeedback: true,
              child: Container(
                height: Dimensions.height20 * 9,
                width: Dimensions.width20 * 9,
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.width20,
                  vertical: Dimensions.height20,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: alarmController.alarm ? AppColors.primary5 : AppColors.grey4,
                ),
                child: Image.asset(
                  AppConstants.getPngAsset('power'),
                  color: alarmController.alarm ? Colors.white : AppColors.black1,
                  height: Dimensions.height20 * 10,
                  width: Dimensions.width20 * 10,
                ),
              ),
            ),
            SizedBox(height: Dimensions.height30),
            Text(
              alarmController.alarm ? 'Deliver Loudly' : 'Deliver Silently',
              style: TextStyle(
                fontSize: Dimensions.font14,
                fontWeight: FontWeight.w300,
              ),
            ),
            SizedBox(height: Dimensions.height40),
            Row(
              children: [
                // Flashlight Card
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.width10,
                      vertical: Dimensions.height10,
                    ),
                    height: Dimensions.height100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radius15),
                      color: alarmController.flash
                          ? Colors.amber.withOpacity(0.2)
                          : AppColors.grey4.withOpacity(0.3),
                      border: Border.all(
                        color: alarmController.flash
                            ? Colors.amber
                            : AppColors.grey4,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.flashlight_on,
                              color: alarmController.flash
                                  ? Colors.amber.shade700
                                  : AppColors.grey5,
                              size: Dimensions.iconSize20,
                            ),
                            Text(
                              'Flashlight',
                              style: TextStyle(
                                fontSize: Dimensions.font15,
                                fontWeight: FontWeight.w500,
                                color: alarmController.flash
                                    ? Colors.black
                                    : AppColors.grey5,
                              ),
                            ),
                            Text(
                              'Flash while ringing',
                              style: TextStyle(
                                fontSize: Dimensions.font10,
                                fontWeight: FontWeight.w300,
                                color: AppColors.grey5,
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: switchFlash,
                          child: Icon(
                            alarmController.flash
                                ? Icons.toggle_on
                                : Icons.toggle_off,
                            size: Dimensions.iconSize30,
                            color: alarmController.flash
                                ? Colors.amber.shade700
                                : AppColors.grey4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: Dimensions.width20),
                // Vibrate Card
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.width10,
                      vertical: Dimensions.height10,
                    ),
                    height: Dimensions.height100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radius15),
                      color: alarmController.vibrate
                          ? AppColors.primary5.withOpacity(0.2)
                          : AppColors.grey4.withOpacity(0.3),
                      border: Border.all(
                        color: alarmController.vibrate
                            ? AppColors.primary5
                            : AppColors.grey4,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.vibration,
                              color: alarmController.vibrate
                                  ? AppColors.primary5
                                  : AppColors.grey5,
                              size: Dimensions.iconSize20,
                            ),
                            Text(
                              'Vibrate',
                              style: TextStyle(
                                fontSize: Dimensions.font15,
                                fontWeight: FontWeight.w500,
                                color: alarmController.vibrate
                                    ? Colors.black
                                    : AppColors.grey5,
                              ),
                            ),
                            Text(
                              'Vibrate while ringing',
                              style: TextStyle(
                                fontSize: Dimensions.font10,
                                fontWeight: FontWeight.w300,
                                color: AppColors.grey5,
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: switchVibrate,
                          child: Icon(
                            alarmController.vibrate
                                ? Icons.toggle_on
                                : Icons.toggle_off,
                            size: Dimensions.iconSize30,
                            color: alarmController.vibrate
                                ? AppColors.primary5
                                : AppColors.grey4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: Dimensions.height40),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb, color: AppColors.grey5),
                SizedBox(width: Dimensions.width10),
                Expanded(
                  child: Text(
                    'For best results turn on Vibration when you are in crowded areas and also turn on flashlight at night',
                    style: TextStyle(
                      fontSize: Dimensions.font14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.grey5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}