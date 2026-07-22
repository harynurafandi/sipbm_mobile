import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String _defaultUrl = 'https://tutu-varsity-cartwheel.ngrok-free.dev/api';
  static String? _cachedUrl;

  static Future<String> get baseUrl async {
    if (_cachedUrl != null) return _cachedUrl!;
    final prefs = await SharedPreferences.getInstance();
    _cachedUrl = prefs.getString('api_url') ?? _defaultUrl;
    return _cachedUrl!;
  }

  static Future<void> setBaseUrl(String url) async {
    _cachedUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_url', url);
  }

  static const String loginEndpoint = '/login';
  static const String mahasiswaEndpoint = '/mahasiswa';
  static const String jadwalEndpoint = '/jadwal';
  static const String kegiatanEndpoint = '/kegiatan';
  static const String absensiEndpoint = '/absensi';
  static const String fuzzyEndpoint = '/fuzzy';
}
