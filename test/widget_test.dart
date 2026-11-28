import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/config/nim_config.dart';
import 'package:untitled2/main.dart';
import 'package:untitled2/models/admin.dart';
import 'package:untitled2/models/user_model.dart';
import 'package:untitled2/services/admin_service.dart';
import 'package:untitled2/services/user_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      UserService.storageKey: jsonEncode([
        {
          'id': 1,
          'name': 'User Uji',
          'email': 'user@example.com',
          'address': {'city': 'Jakarta'},
        },
      ]),
      AdminService.storageKey: jsonEncode([
        {
          'id': 801,
          'name': 'Admin Uji',
          'email': 'admin@example.com',
          'department': 'Teknologi',
        },
      ]),
    });
  });

  test('ID tugas dihitung dari tiga digit NIM contoh', () {
    expect(nimLastThreeDigits, '009');
    expect(assignedUserId, 1589);
    expect(assignedAdminId, 801);
  });

  test('model User membaca kota dari JSON API', () {
    final user = User.fromJson({
      'id': '12',
      'name': 'Ayu',
      'email': 'ayu@example.com',
      'address': {'city': 'Bandung'},
    });

    expect(user.id, 12);
    expect(user.city, 'Bandung');
  });

  test('model Admin membaca department dari JSON', () {
    final admin = Admin.fromJson({
      'id': 801,
      'name': 'Ayu',
      'email': 'ayu@example.com',
      'company': {'name': 'Teknologi'},
    });

    expect(admin.department, 'Teknologi');
  });

  test('User POST, GET, PUT, PATCH, dan DELETE bekerja', () async {
    final created = await UserService.createUser('User Baru', 'baru@mail.test');
    expect(created.id, assignedUserId);
    expect((await UserService.getUser(assignedUserId)).name, 'User Baru');

    final updated = await UserService.updateUser(
      assignedUserId,
      'Nama Diperbarui',
      'update@mail.test',
    );
    expect(updated.email, 'update@mail.test');

    final patched = await UserService.patchUser(assignedUserId);
    expect(patched.name, 'Nama Diperbarui - Flutter Developer');
    expect((await UserService.patchUser(assignedUserId)).name, patched.name);

    expect(await UserService.deleteUser(assignedUserId), isTrue);
    expect(await UserService.deleteUser(assignedUserId), isFalse);
  });

  test('Admin dapat dicari dan dihapus berdasarkan ID', () async {
    final admins = await AdminService.getAdmins();
    expect(admins.single.id, assignedAdminId);
    expect((await AdminService.getAdmin(assignedAdminId)).name, 'Admin Uji');

    expect(await AdminService.deleteAdmin(assignedAdminId), isTrue);
    expect(await AdminService.deleteAdmin(assignedAdminId), isFalse);
    expect(await AdminService.getAdmins(), isEmpty);
  });

  testWidgets('aplikasi menampilkan tab daftar User dan Admin', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Data & Layanan'), findsOneWidget);
    expect(find.text('Daftar User'), findsOneWidget);
    expect(find.text('User Uji'), findsOneWidget);

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Admin'), findsOneWidget);
    expect(find.text('Admin Uji'), findsOneWidget);
  });
}
