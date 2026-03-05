import 'package:shared_preferences/shared_preferences.dart';

class DeviceIdService {
  DeviceIdService._internal();

  static final DeviceIdService _instance = DeviceIdService._internal();

  factory DeviceIdService() {
    return _instance;
  }

  static const String _key = 'device_id';

  Future<String> getOrCreateDeviceId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? existing = prefs.getString(_key);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final String generated = DateTime.now().millisecondsSinceEpoch.toString();
    await prefs.setString(_key, generated);
    return generated;
  }
}

