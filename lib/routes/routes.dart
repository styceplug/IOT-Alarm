


import 'package:alarm/screens/home/home_screen.dart';
import 'package:alarm/screens/home/pages/alarm_history_screen.dart';
import 'package:alarm/screens/home/pages/alarm_screen.dart';
import 'package:alarm/screens/home/pages/profile_screen.dart';
import 'package:get/get.dart';

import '../screens/splash/onboarding_screen.dart';
import '../screens/splash/splash_screen.dart';

class AppRoutes {
  //general
  static const String splashScreen = '/splash-screen';
  static const String onboardingScreen = '/onboarding-screen';
  static const String homeScreen = '/home-screen';
  static const String alarmScreen = '/alarm-screen';
  static const String profileScreen = '/profile-screen';
  static const String alarmHistoryScreen = '/alarm-history-screen';







  static final routes = [

    GetPage(
      name: splashScreen,
      page: () {
        return const SplashScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: onboardingScreen,
      page: () {
        return const OnboardingScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: homeScreen,
      page: () {
        return const HomeScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: alarmScreen,
      page: () {
        return const AlarmScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: profileScreen,
      page: () {
        return const ProfileScreen();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: alarmHistoryScreen,
      page: () {
        return const AlarmHistoryScreen();
      },
      transition: Transition.fadeIn,
    ),








  ];
}



