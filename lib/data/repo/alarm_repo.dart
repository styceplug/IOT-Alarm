import 'package:get/get.dart';
import 'package:alarm/data/api/api_client.dart';
import 'package:alarm/utils/app_constants.dart';

import '../../models/app_models.dart';



class AlarmRepo {
  final ApiClient apiClient;
  AlarmRepo({required this.apiClient});

  Future<Response> putDeviceToken(String endpoint, Map<String, dynamic> body) async {
    return await apiClient.put(endpoint, body);
  }

  Future<Response> getAlarmById(String alarmId) async {
    final url = '${AppConstants.GET_ALARM}/$alarmId';
    return await apiClient.getData(url);
  }
}