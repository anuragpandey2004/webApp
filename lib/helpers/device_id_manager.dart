import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;

class DeviceIdManager {
  static const MethodChannel _channel = MethodChannel('device_id_channel');

  // Get device ID (ANDROID_ID or fallback)
  static Future<String> getDeviceId() async {
    try {
      final androidId = await _channel.invokeMethod<String>('getAndroidId');
      if (androidId != null && androidId.isNotEmpty && androidId != "unknown") {
        return androidId;
      }
    } catch (_) {}

    return _getOrCreateFallbackId();
  }

  // Fallback persistent UUID stored in external storage
  static Future<String> _getOrCreateFallbackId() async {
    final dir = await getExternalStorageDirectory();
    final file = File('${dir!.path}/device_id.txt');

    if (await file.exists()) {
      return await file.readAsString();
    } else {
      final newId = const Uuid().v4();
      await file.writeAsString(newId);
      return newId;
    }
  }

  // Send device ID to backend
  static Future<bool> sendToServer(String deviceId) async {
    try {
      final response = await http.post(
        Uri.parse('http://YOUR_LOCAL_SERVER_IP:PORT/register'), // Change this
        body: {'device_id': deviceId},
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
