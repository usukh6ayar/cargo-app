import 'package:sqflite/sqflite.dart';

import '../core/app_exception.dart';
import '../core/password.dart';
import '../models/app_user.dart';

class AuthRepository {
  AuthRepository(this._db);
  final Database _db;

  static const _duplicatePhone = 'Энэ утас бүртгэлтэй байна';
  static const _wrongCredentials = 'Утас эсвэл нууц үг буруу';

  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final cleanPhone = phone.trim();
    final exists = await _db.query(
      'users',
      columns: ['id'],
      where: 'phone = ?',
      whereArgs: [cleanPhone],
      limit: 1,
    );
    if (exists.isNotEmpty) throw const AppException(_duplicatePhone);

    final salt = generateSalt();
    try {
      final id = await _db.insert('users', {
        'name': name.trim(),
        'phone': cleanPhone,
        'password_hash': hashPassword(password, salt),
        'salt': salt,
        // aplaas burtguulsen hun urgelj user
        'role': UserRole.user.name,
      });
      return AppUser(
        id: id,
        name: name.trim(),
        phone: cleanPhone,
        role: UserRole.user,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException(_duplicatePhone);
      }
      rethrow;
    }
  }

  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    final rows = await _db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone.trim()],
      limit: 1,
    );
    // utas buruu uu, nuuts ug buruu uu gedgiig ilgahgui
    if (rows.isEmpty) throw const AppException(_wrongCredentials);

    final row = rows.first;
    final ok = verifyPassword(
      password,
      row['salt'] as String,
      row['password_hash'] as String,
    );
    if (!ok) throw const AppException(_wrongCredentials);
    return AppUser.fromMap(row);
  }

  Future<AppUser?> findById(int id) async {
    final rows = await _db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }
}
