import 'dart:convert';

import 'package:get/get.dart';
import 'package:alarm/data/api/api_client.dart';
import 'package:alarm/utils/app_constants.dart';
import 'package:http/http.dart' as http;

import '../../models/app_models.dart';



class AlarmRepo {
  final ApiClient apiClient;
  AlarmRepo({required this.apiClient});

  Future<DeviceTokenResponse> addDeviceToken(DeviceTokenModel tokenModel) async {
    final url = Uri.parse(AppConstants.BASE_URL + AppConstants.ADD_DEVICE_TOKEN);

    print('➡️ Sending device token: ${tokenModel.token}, platform: ${tokenModel.platform}');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(tokenModel.toJson()),
    );

    if (response.statusCode == 200) {
      return DeviceTokenResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add device token: ${response.body}');
    }
  }

}