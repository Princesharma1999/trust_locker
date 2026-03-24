import 'dart:typed_data';

/// Holds vault decryption key in memory only. Set when user enters PIN; cleared on logout.
/// Data layer reads from here to encrypt/decrypt assets.
class VaultKeyHolder {
  static Uint8List? _key;

  static Uint8List? get key => _key;

  static void setKey(Uint8List k) {
    _key = Uint8List.fromList(k);
  }

  static void clearKey() {
    _key = null;
  }

  static bool get isUnlocked => _key != null;
}
