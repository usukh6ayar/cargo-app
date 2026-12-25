import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

// hun bur oor salt -> ijil nuuts ugtei 2 hunii hash oor garna
String generateSalt() {
  final rnd = Random.secure();
  final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
  return base64Url.encode(bytes);
}

String hashPassword(String password, String salt) =>
    sha256.convert(utf8.encode('$salt:$password')).toString();

bool verifyPassword(String password, String salt, String hash) =>
    hashPassword(password, salt) == hash;
