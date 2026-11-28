import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/nim_config.dart';
import '../models/admin.dart';
import 'local_json_store.dart';

class AdminService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String storageKey = 'admins_json';

  static Future<List<Admin>> getAdmins() async {
    final admins = await _readAdmins();
    return admins.map(Admin.fromJson).toList();
  }

  static Future<Admin> getAdmin(int id) async {
    final admins = await _readAdmins();
    final index = admins.indexWhere((admin) => _readId(admin['id']) == id);
    if (index == -1) {
      throw Exception('Data Admin dengan ID $id tidak ditemukan.');
    }
    return Admin.fromJson(admins[index]);
  }

  static Future<bool> deleteAdmin(int id) async {
    final admins = await _readAdmins();
    final initialLength = admins.length;
    admins.removeWhere((admin) => _readId(admin['id']) == id);
    if (admins.length == initialLength) return false;

    await LocalJsonStore.write(storageKey, admins);
    return true;
  }

  static Future<List<Map<String, dynamic>>> _readAdmins() async {
    final savedAdmins = await LocalJsonStore.read(storageKey);
    if (savedAdmins != null) return savedAdmins;

    final sourceUsers = await _fetchInitialUsers();
    final admins = sourceUsers.indexed.map((entry) {
      final index = entry.$1;
      final user = entry.$2;
      final company = user['company'];
      return Admin(
        id: assignedAdminId + index,
        name: user['name']?.toString() ?? '',
        email: user['email']?.toString() ?? '',
        department: company is Map
            ? company['name']?.toString() ?? 'Umum'
            : 'Umum',
      ).toJson();
    }).toList();
    await LocalJsonStore.write(storageKey, admins);
    return admins;
  }

  static Future<List<Map<String, dynamic>>> _fetchInitialUsers() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/users'))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        throw HttpException('GET /users mengembalikan ${response.statusCode}.');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Respons GET /users bukan berupa daftar.');
      }
      return decoded.map((item) {
        if (item is! Map) {
          throw const FormatException('Data Admin dari server tidak valid.');
        }
        return Map<String, dynamic>.from(item);
      }).toList();
    } on SocketException catch (error) {
      debugPrint('GET Admin offline, memakai data cadangan: $error');
    } on http.ClientException catch (error) {
      debugPrint('GET Admin gagal, memakai data cadangan: $error');
    } on TimeoutException catch (error) {
      debugPrint('GET Admin timeout, memakai data cadangan: $error');
    } on HttpException catch (error) {
      debugPrint('GET Admin gagal, memakai data cadangan: $error');
    } on FormatException catch (error) {
      debugPrint(
        'Respons GET Admin tidak valid, memakai data cadangan: $error',
      );
    }
    return _defaultAdmins
        .asMap()
        .entries
        .map(
          (entry) => Admin(
            id: assignedAdminId + entry.key,
            name: entry.value['name']!,
            email: entry.value['email']!,
            department: entry.value['department']!,
          ).toJson(),
        )
        .toList();
  }

  static int _readId(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? -1;
  }

  static const List<Map<String, String>> _defaultAdmins = [
    {
      'name': 'Leanne Graham',
      'email': 'Sincere@april.biz',
      'department': 'Romaguera-Crona',
    },
    {
      'name': 'Ervin Howell',
      'email': 'Shanna@melissa.tv',
      'department': 'Deckow-Crist',
    },
    {
      'name': 'Clementine Bauch',
      'email': 'Nathan@yesenia.net',
      'department': 'Romaguera-Jacobson',
    },
    {
      'name': 'Patricia Lebsack',
      'email': 'Julianne.OConner@kory.org',
      'department': 'Robel-Corkery',
    },
    {
      'name': 'Chelsey Dietrich',
      'email': 'Lucio_Hettinger@annie.ca',
      'department': 'Keebler LLC',
    },
    {
      'name': 'Mrs. Dennis Schulist',
      'email': 'Karley_Dennis@jasper.info',
      'department': 'Considine-Lockman',
    },
    {
      'name': 'Kurtis Weissnat',
      'email': 'Telly.Hoeger@billy.biz',
      'department': 'Johns Group',
    },
    {
      'name': 'Nicholas Runolfsdottir V',
      'email': 'Sherwood@rosamond.me',
      'department': 'Abernathy Group',
    },
    {
      'name': 'Glenna Reichert',
      'email': 'Chaim_McDermott@dana.io',
      'department': 'Yost and Sons',
    },
    {
      'name': 'Clementina DuBuque',
      'email': 'Rey.Padberg@karina.biz',
      'department': 'Hoeger LLC',
    },
  ];
}
