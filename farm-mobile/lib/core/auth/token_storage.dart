import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const accessKey = 'agrilink.access_token';
  static const refreshKey = 'agrilink.refresh_token';

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<String?> accessToken() => _read(accessKey);
  Future<String?> refreshToken() => _read(refreshKey);

  Future<void> save({required String access, required String refresh}) async {
    try {
      await _storage.write(key: accessKey, value: access);
      await _storage.write(key: refreshKey, value: refresh);
    } on PlatformException {
      // Keep the in-memory session active when secure storage is unavailable.
    } on MissingPluginException {
      // Keep the in-memory session active when secure storage is unavailable.
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: accessKey);
      await _storage.delete(key: refreshKey);
    } on PlatformException {
      // Local logout still completes when secure storage is unavailable.
    } on MissingPluginException {
      // Local logout still completes when secure storage is unavailable.
    }
  }
}
