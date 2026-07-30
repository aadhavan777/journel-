import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/constants.dart';

class SecurityService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  String _generateSalt() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }

  String _hashSecret(String secret, String salt) {
    final bytes = utf8.encode(secret + salt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> hasPinSet() async {
    final hash = await _secureStorage.read(key: AppConstants.pinHashKey);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setPin(String pin, {required String securityQuestion, required String securityAnswer}) async {
    final salt = _generateSalt();
    final hash = _hashSecret(pin, salt);

    final answerSalt = _generateSalt();
    final answerHash = _hashSecret(securityAnswer.trim().toLowerCase(), answerSalt);

    await _secureStorage.write(key: AppConstants.pinSaltKey, value: salt);
    await _secureStorage.write(key: AppConstants.pinHashKey, value: hash);
    await _secureStorage.write(key: AppConstants.securityQuestionKey, value: securityQuestion);
    await _secureStorage.write(key: 'user_answer_salt', value: answerSalt);
    await _secureStorage.write(key: AppConstants.securityAnswerHashKey, value: answerHash);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _secureStorage.read(key: AppConstants.pinSaltKey);
    final storedHash = await _secureStorage.read(key: AppConstants.pinHashKey);

    if (salt == null || storedHash == null) return false;

    final computedHash = _hashSecret(pin, salt);
    return computedHash == storedHash;
  }

  Future<String?> getSecurityQuestion() async {
    return await _secureStorage.read(key: AppConstants.securityQuestionKey);
  }

  Future<bool> verifySecurityAnswer(String answer) async {
    final salt = await _secureStorage.read(key: 'user_answer_salt');
    final storedHash = await _secureStorage.read(key: AppConstants.securityAnswerHashKey);

    if (salt == null || storedHash == null) return false;

    final computedHash = _hashSecret(answer.trim().toLowerCase(), salt);
    return computedHash == storedHash;
  }

  Future<void> removePin() async {
    await _secureStorage.delete(key: AppConstants.pinHashKey);
    await _secureStorage.delete(key: AppConstants.pinSaltKey);
    await _secureStorage.delete(key: AppConstants.securityQuestionKey);
    await _secureStorage.delete(key: AppConstants.securityAnswerHashKey);
    await _secureStorage.delete(key: 'user_answer_salt');
  }
}
