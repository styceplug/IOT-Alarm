import 'package:alarm/controllers/alarm_controller.dart';
import 'package:alarm/controllers/app_controller.dart';
import 'package:alarm/routes/routes.dart';
import 'package:alarm/utils/app_constants.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'firebase_options.dart';
import 'helpers/dependencies.dart' as dep;
import 'helpers/push_notification.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(
    NotificationService.firebaseMessagingBackgroundHandler,
  );
  await dep.init();
  await NotificationService.initialize();
  HardwareKeyboard.instance.clearState();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AlarmController>(
      builder: (_) {
        return GetBuilder<AppController>(builder: (_){
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppConstants.APP_NAME,
            getPages: AppRoutes.routes,
            initialRoute: AppRoutes.splashScreen,
          );
        });
      },
    );
  }
}
