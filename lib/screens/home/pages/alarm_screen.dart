import 'package:alarm/controllers/alarm_controller.dart';
import 'package:alarm/routes/routes.dart';
import 'package:alarm/utils/colors.dart';
import 'package:alarm/utils/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/app_constants.dart';
import '../../../widgets/custom_appbar.dart';

class AlarmScreen extends StatelessWidget {
  AlarmScreen({Key? key}) : super(key: key);

  final AlarmController alarmController = Get.find<AlarmController>();

  void _toggleFlash() {
    alarmController.updateAlertSettings(
      flash: !alarmController.flash.value,
      vibrate: alarmController.vibrate.value,
      alarm: alarmController.alarm.value,
    );
  }

  void _toggleVibrate() {
    alarmController.updateAlertSettings(
      flash: alarmController.flash.value,
      vibrate: !alarmController.vibrate.value,
      alarm: alarmController.alarm.value,
    );
  }

  void _toggleAlarm() {
    alarmController.updateAlertSettings(
      flash: alarmController.flash.value,
      vibrate: alarmController.vibrate.value,
      alarm: !alarmController.alarm.value,
    );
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
          onTap: () => Get.toNamed(AppRoutes.alarmHistoryScreen),
          child: const Icon(Icons.history, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.width20,
          vertical: Dimensions.height20,
        ),
        child: Obx(
              () => Column(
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
                onTap: _toggleAlarm,
                child: Container(
                  height: Dimensions.height20 * 9,
                  width: Dimensions.width20 * 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: alarmController.alarm.value
                        ? AppColors.primary5
                        : AppColors.grey4,
                  ),
                  child: Center(
                    child: Image.asset(
                      AppConstants.getPngAsset('power'),
                      color: alarmController.alarm.value
                          ? Colors.white
                          : AppColors.black1,
                    ),
                  ),
                ),
              ),

              SizedBox(height: Dimensions.height30),

              Text(
                alarmController.alarm.value
                    ? 'Deliver Loudly'
                    : 'Deliver Silently',
                style: TextStyle(
                  fontSize: Dimensions.font14,
                  fontWeight: FontWeight.w300,
                ),
              ),

              SizedBox(height: Dimensions.height40),

              Row(
                children: [
                  _SettingCard(
                    title: 'Flashlight',
                    subtitle: 'Flash while ringing',
                    icon: Icons.flashlight_on,
                    active: alarmController.flash.value,
                    activeColor: Colors.amber,
                    onTap: _toggleFlash,
                  ),
                  SizedBox(width: Dimensions.width20),
                  _SettingCard(
                    title: 'Vibrate',
                    subtitle: 'Vibrate while ringing',
                    icon: Icons.vibration,
                    active: alarmController.vibrate.value,
                    activeColor: AppColors.primary5,
                    onTap: _toggleVibrate,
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
                      'For best results turn on Vibration in crowded areas and Flashlight at night',
                      style: TextStyle(
                        fontSize: Dimensions.font14,
                        color: AppColors.grey5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _SettingCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: Dimensions.height100,
        padding: EdgeInsets.all(Dimensions.width10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radius15),
          color: active
              ? activeColor.withOpacity(0.2)
              : AppColors.grey4.withOpacity(0.3),
          border: Border.all(
            color: active ? activeColor : AppColors.grey4,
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
                Icon(icon, color: active ? activeColor : AppColors.grey5),
                SizedBox(height: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Dimensions.font15,
                    fontWeight: FontWeight.w500,
                    color: active ? Colors.black : AppColors.grey5,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: Dimensions.font10,
                    color: AppColors.grey5,
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: onTap,
              child: Icon(
                active ? Icons.toggle_on : Icons.toggle_off,
                size: Dimensions.iconSize30,
                color: active ? activeColor : AppColors.grey4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}