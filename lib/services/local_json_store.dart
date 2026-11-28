import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalJsonStore {
  static Future<List<Map<String, dynamic>>?> read(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString(key);
    if (json == null || json.isEmpty) return null;

    final decoded = jsonDecode(json);
    if (decoded is! List) {
      throw FormatException('Data lokal "$key" harus berupa daftar JSON.');
    }

    return decoded.map((item) {
      if (item is! Map) {
        throw FormatException('Item pada "$key" harus berupa objek JSON.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  static Future<void> write(
    String key,
    List<Map<String, dynamic>> values,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(key, jsonEncode(values));
    if (!saved) {
      throw StateError('Gagal menyimpan data lokal "$key".');
    }
  }
}
