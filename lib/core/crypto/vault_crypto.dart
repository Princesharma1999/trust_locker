import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/gcm.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';

/// E2E encryption for vault: AES-256-GCM, key from PBKDF2.
/// Only the user (with vault PIN) can decrypt; DB and app owner cannot.
class VaultCrypto {
  static const int _pbkdf2Iterations = 100000;
  static const int _keyBytes = 32;
  static const int _saltBytes = 16;
  static const int _nonceBytes = 12;
  static const int _macBits = 128;

  /// Generate random salt for key derivation (store in Firestore user doc).
  static Uint8List generateSalt() => _randomBytes(_saltBytes);

  /// Derive 256-bit key from vault PIN + salt. Never store the key.
  static Uint8List deriveKey(String pin, Uint8List salt) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    derivator.init(Pbkdf2Parameters(salt, _pbkdf2Iterations, _keyBytes));
    final pinBytes = Uint8List.fromList(utf8.encode(pin));
    final key = Uint8List(_keyBytes);
    derivator.deriveKey(pinBytes, 0, key, 0);
    return key;
  }

  /// Fingerprint of key to verify correct PIN (store in Firestore).
  static String keyFingerprint(Uint8List key) {
    final digest = SHA256Digest();
    final hash = digest.process(key);
    return base64Url.encode(hash);
  }

  /// Encrypt plaintext; returns base64(nonce + ciphertext + tag).
  static String encryptString(String plaintext, Uint8List key) {
    final plain = Uint8List.fromList(utf8.encode(plaintext));
    final out = encryptBytes(plain, key);
    return base64Url.encode(out);
  }

  /// Decrypt base64(nonce + ciphertext + tag) to string.
  static String decryptString(String encryptedBase64, Uint8List key) {
    final raw = base64Url.decode(encryptedBase64);
    final bytes = decryptBytes(raw, key);
    return utf8.decode(bytes);
  }

  /// Encrypt bytes; returns nonce (12) + ciphertext + tag (16).
  static Uint8List encryptBytes(Uint8List plaintext, Uint8List key) {
    final nonce = _randomBytes(_nonceBytes);
    final cipher = GCMBlockCipher(AESEngine());
    cipher.init(
      true,
      AEADParameters(
        KeyParameter(key),
        _macBits,
        nonce,
        Uint8List(0),
      ),
    );
    final cipherText = cipher.process(plaintext);
    final out = Uint8List(nonce.length + cipherText.length);
    out.setRange(0, nonce.length, nonce);
    out.setRange(nonce.length, out.length, cipherText);
    return out;
  }

  /// Decrypt bytes (nonce + ciphertext + tag).
  static Uint8List decryptBytes(Uint8List encrypted, Uint8List key) {
    if (encrypted.length <= _nonceBytes + 16) throw ArgumentError('Invalid encrypted data');
    final nonce = encrypted.sublist(0, _nonceBytes);
    final cipherText = encrypted.sublist(_nonceBytes);
    final cipher = GCMBlockCipher(AESEngine());
    cipher.init(
      false,
      AEADParameters(
        KeyParameter(key),
        _macBits,
        nonce,
        Uint8List(0),
      ),
    );
    return cipher.process(cipherText);
  }

  static Uint8List _randomBytes(int length) {
    final rnd = Random.secure();
    return Uint8List.fromList(List.generate(length, (_) => rnd.nextInt(256)));
  }
}
