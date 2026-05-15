import 'package:encrypt/encrypt.dart';

class EncryptionService {
  // 32-byte key for AES encryption (normally you'd generate this securely and store in secure storage)
  static final Key _key = Key.fromUtf8('my32lengthsupersecretnooneknows1'); 
  static final IV _iv = IV.fromUtf8('my16lengthiv1234'); // Fixed IV for consistency across restarts
  static final Encrypter _encrypter = Encrypter(AES(_key));

  static String encrypt(String plainText) {
    if (plainText.isEmpty) return plainText;
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  static String decrypt(String encryptedText) {
    if (encryptedText.isEmpty) return encryptedText;
    try {
      final decrypted = _encrypter.decrypt64(encryptedText, iv: _iv);
      return decrypted;
    } catch (e) {
      // If decryption fails, maybe it wasn't encrypted (legacy data)
      return encryptedText;
    }
  }
}
