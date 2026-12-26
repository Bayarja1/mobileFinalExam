import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Хэлбэр: `давталт:salt:hash` (salt нь хэрэглэгч бүрд санамсаргүй).
const _iterations = 20000;

String hashPassword(String password, {Random? random}) {
  final rng = random ?? Random.secure();
  final salt = List<int>.generate(16, (_) => rng.nextInt(256));
  final hash = _pbkdf2(password, salt, _iterations);
  return '$_iterations:${base64Encode(salt)}:${base64Encode(hash)}';
}

bool verifyPassword(String password, String stored) {
  final parts = stored.split(':');
  if (parts.length != 3) return false;
  final expected = base64Decode(parts[2]);
  final actual = _pbkdf2(password, base64Decode(parts[1]), int.parse(parts[0]));
  if (actual.length != expected.length) return false;
  var diff = 0;
  for (var i = 0; i < actual.length; i++) {
    diff |= actual[i] ^ expected[i];
  }
  return diff == 0;
}

List<int> _pbkdf2(String password, List<int> salt, int iterations) {
  final hmac = Hmac(sha256, utf8.encode(password));
  var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(u);
  for (var i = 1; i < iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= u[j];
    }
  }
  return result;
}
