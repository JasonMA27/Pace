import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'database_tables.dart';

class UserMethods {
  UserMethods._();

  static const _uuid = Uuid();

  static final _passwordHasher = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 120000,
    bits: 256,
  );

  static Future<int> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final salt = randomBytes(16);
    final derivedKey = await _passwordHasher.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    final passwordHash = await derivedKey.extractBytes();

    return db.insert('users', {
      'id': _uuid.v4(),
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password_salt': _toHex(salt),
      'password_hash': _toHex(passwordHash),
    });
  }

  /// Returns the user (without password fields) when the credentials match.
  /// Returns null when the email or password is incorrect.
  static Future<Map<String, Object?>?> login({
    required String email,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final user = rows.first;
    final saltHex = user['password_salt'] as String?;
    final hashHex = user['password_hash'] as String?;

    // These will be null for accounts created before the password columns existed.
    if (saltHex == null || hashHex == null) return null;

    final salt = _fromHex(saltHex);
    final storedHash = _fromHex(hashHex);
    final derivedKey = await _passwordHasher.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    final enteredHash = await derivedKey.extractBytes();

    if (!constantTimeBytesEquality.equals(storedHash, enteredHash)) {
      return null;
    }

    final safeUser = Map<String, Object?>.from(user)
      ..remove('password_salt')
      ..remove('password_hash');

    return safeUser;
  }

  static Future<List<Map<String, Object?>>> getUsers() async {
    final db = await DatabaseHelper.instance.database;
    return db.query(
      'users',
      columns: ['id', 'name', 'email'],
      orderBy: 'name COLLATE NOCASE',
    );
  }

  static Future<int> deleteUser(String id) async {
    final db = await DatabaseHelper.instance.database;
    return db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  static String _toHex(List<int> bytes) =>
      bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

  static List<int> _fromHex(String value) => [
        for (var i = 0; i < value.length; i += 2)
          int.parse(value.substring(i, i + 2), radix: 16),
      ];
}