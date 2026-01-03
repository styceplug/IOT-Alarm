import 'package:alarm/controllers/alarm_controller.dart';
import 'package:alarm/utils/app_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../data/repo/app_repo.dart';
import '../screens/home/pages/alarm_screen.dart';
import '../screens/home/pages/profile_screen.dart';

class AppController extends GetxController {
  final AppRepo appRepo;

  AppController({required this.appRepo});

  var currentAppPage = 0.obs;
  PageController pageController = PageController();
  AlarmController alarmController = Get.find<AlarmController>();

  final List<Widget> pages = [AlarmScreen(), ProfileScreen()];

  @override
  void onInit() {
    initializeApp();
    super.onInit();
  }

  void initializeApp() async {
    alarmController.saveDeviceToken(AppConstants.ALARM_ID);
    await Future.wait([alarmController.fetchAlarm()]);
  }

  void changeCurrentAppPage(int page, {bool movePage = true}) {
    currentAppPage.value = page;

    if (movePage) {
      if (pageController.hasClients) {
        pageController.animateToPage(
          page,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        );
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (pageController.hasClients) {
            pageController.animateToPage(
              page,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    }

    update();
  }
}
