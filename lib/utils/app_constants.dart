import 'package:flutter/cupertino.dart';

class AppConstants {

  // basic
  static const String APP_NAME = 'ALARM SYSTEM';

  static const String AUTH_TOKEN = 'auth-key';

  static const String BASE_URL = 'https://alarm-system-khve.onrender.com/api';


  static const String ALARM_ID = '68e21861ccaa1b8fc4032dfe';



  //TOKEN
  static const header = 'header';
  static const String lastVersionCheck = 'lastVersionCheck';

  //update
  static const String VERSION_CHECK = '';

  //alarm endpoints
  static const String GET_ALARM = '/v1/alarm';
  static const String GET_ALARM_BY_ID = '/v1/alarm/{alarmId}';
  static const String DELETE_ALARM = '/v1/alarm/{alarmId}';
  static const String TOGGLE_ALARM_STATUS = '/v1/alarm/{alarmId}/toggle';
  static const String ADD_DEVICE_TOKEN = '/v1/alarm/{alarmId}/device-token';






  static const String FIRST_INSTALL = 'first-install';
  static const String REMEMBER_KEY = 'remember-me';



  static String getPngAsset(String image) {
    return 'assets/images/$image.png';
  }
  static String getGifAsset(String image) {
    return 'assets/gifs/$image.gif';
  }

}


