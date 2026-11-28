import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/nim_config.dart';
import '../models/user_model.dart';
import 'local_json_store.dart';

class UserService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String storageKey = 'users_json';
  static const String patchSuffix = ' - Flutter Developer';

  static Future<List<User>> getUsers() async {
    final users = await _readUsers();
    return users.map(User.fromJson).toList();
  }

  static Future<User> getUser(int id) async {
    final users = await _readUsers();
    final user = _findUser(users, id);
    if (user == null) {
      throw Exception('Data User dengan ID $id tidak ditemukan.');
    }
    return User.fromJson(user);
  }

  static Future<User> createUser(String name, String email) async {
    final users = await _readUsers();
    if (users.any((user) => _readId(user['id']) == assignedUserId)) {
      throw StateError('User dengan ID $assignedUserId sudah ada.');
    }

    final user = User(
      id: assignedUserId,
      name: name.trim(),
      email: email.trim(),
      city: 'Indonesia',
    );
    users.add(user.toJson());
    await LocalJsonStore.write(storageKey, users);
    return user;
  }

  static Future<User> updateUser(int id, String name, String email) async {
    final users = await _readUsers();
    final index = users.indexWhere((user) => _readId(user['id']) == id);
    if (index == -1) {
      throw Exception('Gagal memperbarui User: ID $id tidak ditemukan.');
    }

    final updated = User.fromJson(users[index])
        .copyWith(name: name.trim(), email: email.trim());
    users[index] = updated.toJson();
    await LocalJsonStore.write(storageKey, users);
    return updated;
  }

  static Future<User> patchUser(int id) async {
    final users = await _readUsers();
    final index = users.indexWhere((user) => _readId(user['id']) == id);
    if (index == -1) {
      throw Exception('Gagal mengubah nama User: ID $id tidak ditemukan.');
    }

    final current = User.fromJson(users[index]);
    final name = current.name.endsWith(patchSuffix)
        ? current.name
        : '${current.name}$patchSuffix';
    final updated = current.copyWith(name: name);
    users[index] = updated.toJson();
    await LocalJsonStore.write(storageKey, users);
    return updated;
  }

  static Future<bool> deleteUser(int id) async {
    final users = await _readUsers();
    final initialLength = users.length;
    users.removeWhere((user) => _readId(user['id']) == id);
    if (users.length == initialLength) return false;

    await LocalJsonStore.write(storageKey, users);
    return true;
  }

  static Future<List<Map<String, dynamic>>> _readUsers() async {
    final savedUsers = await LocalJsonStore.read(storageKey);
    if (savedUsers != null) return savedUsers;

    final users = await _fetchInitialUsers();
    await LocalJsonStore.write(storageKey, users);
    return users;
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
          throw const FormatException('Data User dari server tidak valid.');
        }
        return Map<String, dynamic>.from(item);
      }).toList();
    } on SocketException catch (error) {
      debugPrint('GET User offline, memakai data cadangan: $error');
    } on http.ClientException catch (error) {
      debugPrint('GET User gagal, memakai data cadangan: $error');
    } on TimeoutException catch (error) {
      debugPrint('GET User timeout, memakai data cadangan: $error');
    } on HttpException catch (error) {
      debugPrint('GET User gagal, memakai data cadangan: $error');
    } on FormatException catch (error) {
      debugPrint('Respons GET User tidak valid, memakai data cadangan: $error');
    }
    return _defaultUsers
        .map((user) => Map<String, dynamic>.from(user))
        .toList();
  }

  static Map<String, dynamic>? _findUser(
    List<Map<String, dynamic>> users,
    int id,
  ) {
    for (final user in users) {
      if (_readId(user['id']) == id) return user;
    }
    return null;
  }

  static int _readId(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? -1;
  }

  static final List<Map<String, dynamic>> _defaultUsers = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'email': 'Sincere@april.biz',
      'address': {'city': 'Gwenborough'},
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'email': 'Shanna@melissa.tv',
      'address': {'city': 'Wisokyburgh'},
    },
    {
      'id': 3,
      'name': 'Clementine Bauch',
      'email': 'Nathan@yesenia.net',
      'address': {'city': 'McKenziehaven'},
    },
    {
      'id': 4,
      'name': 'Patricia Lebsack',
      'email': 'Julianne.OConner@kory.org',
      'address': {'city': 'South Elvis'},
    },
    {
      'id': 5,
      'name': 'Chelsey Dietrich',
      'email': 'Lucio_Hettinger@annie.ca',
      'address': {'city': 'Roscoeview'},
    },
    {
      'id': 6,
      'name': 'Mrs. Dennis Schulist',
      'email': 'Karley_Dennis@jasper.info',
      'address': {'city': 'South Christy'},
    },
    {
      'id': 7,
      'name': 'Kurtis Weissnat',
      'email': 'Telly.Hoeger@billy.biz',
      'address': {'city': 'Howemouth'},
    },
    {
      'id': 8,
      'name': 'Nicholas Runolfsdottir V',
      'email': 'Sherwood@rosamond.me',
      'address': {'city': 'Aliyaview'},
    },
    {
      'id': 9,
      'name': 'Glenna Reichert',
      'email': 'Chaim_McDermott@dana.io',
      'address': {'city': 'Bartholomebury'},
    },
    {
      'id': 10,
      'name': 'Clementina DuBuque',
      'email': 'Rey.Padberg@karina.biz',
      'address': {'city': 'Lebsackbury'},
    },
  ];
}
