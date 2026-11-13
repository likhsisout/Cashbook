import 'package:flutter_test/flutter_test.dart';
import 'package:cashbook/services/backup_encryption_service.dart';

void main() {
  group('BackupEncryptionService Unit Tests', () {
    test('encrypts and decrypts payload correctly with correct password', () {
      final samplePayload = <String, dynamic>{
        'app': 'CashBook',
        'backupVersion': 4,
        'createdAt': '2026-09-02T12:00:00.000',
        'transactions': [
          {
            'id': 1,
            'type': 'income',
            'amount': 50000,
            'category': 'Salary',
            'date': '2026-09-01T09:00:00.000',
            'note': 'Main monthly pay',
          }
        ],
        'settings': {'currency_symbol': '৳', 'theme_mode': 'system'},
      };

      const password = 'SecureUserPassword!123';

      final encrypted = BackupEncryptionService.encryptJson(
        payload: samplePayload,
        password: password,
      );

      expect(encrypted['app'], equals('CashBook'));
      expect(encrypted['format'], equals('encrypted_backup'));
      expect(encrypted['cipher'], equals('aes-256-gcm'));
      expect(encrypted['version'], equals(2));
      expect(encrypted['ciphertext'], isNotEmpty);
      expect(BackupEncryptionService.isEncryptedBackup(encrypted), isTrue);

      final decrypted = BackupEncryptionService.decryptJson(
        encryptedEnvelope: encrypted,
        password: password,
      );

      expect(decrypted['app'], equals('CashBook'));
      expect(decrypted['backupVersion'], equals(4));
      expect(decrypted['transactions'], isA<List>());
      expect((decrypted['transactions'] as List).length, equals(1));
      expect(decrypted['settings']['currency_symbol'], equals('৳'));
    });

    test('throws FormatException on wrong password', () {
      final samplePayload = <String, dynamic>{
        'app': 'CashBook',
        'backupVersion': 4,
        'transactions': [],
        'settings': {},
      };

      final encrypted = BackupEncryptionService.encryptJson(
        payload: samplePayload,
        password: 'CorrectPassword123',
      );

      expect(
        () => BackupEncryptionService.decryptJson(
          encryptedEnvelope: encrypted,
          password: 'WrongPassword456',
        ),
        throwsFormatException,
      );
    });

    test('throws FormatException on corrupted envelope', () {
      final samplePayload = <String, dynamic>{
        'app': 'CashBook',
        'backupVersion': 4,
        'transactions': [],
        'settings': {},
      };

      final encrypted = BackupEncryptionService.encryptJson(
        payload: samplePayload,
        password: 'Password123',
      );

      final corrupted = Map<String, dynamic>.from(encrypted)
        ..['ciphertext'] = 'CorruptedBase64String==';

      expect(
        () => BackupEncryptionService.decryptJson(
          encryptedEnvelope: corrupted,
          password: 'Password123',
        ),
        throwsFormatException,
      );
    });

    test('still opens a version 1 (AES-CBC) backup', () {
      const legacy = <String, dynamic>{
        'app': 'CashBook',
        'format': 'encrypted_backup',
        'version': 1,
        'kdf': 'pbkdf2_sha256',
        'iterations': 10000,
        'salt': 'PR9mhK1n/pXPhjzT8mdD4w==',
        'iv': 'pwje6Su/rJe95jchdLESAg==',
        'cipher': 'aes-256-cbc',
        'ciphertext':
            'Gl44vN7fwlugZ84LBvwMCQ3NrLMI0CRBbfwMnrKx8+A9fjsiKOrChT78HZedEC310RW87HcF1AuGR4GE/1M7WA==',
      };

      final decrypted = BackupEncryptionService.decryptJson(
        encryptedEnvelope: legacy,
        password: 'OldPassword#1',
      );
      expect(decrypted['marker'], equals('legacy-v1'));
    });

    test('rejects a backup whose ciphertext was altered', () {
      final encrypted = BackupEncryptionService.encryptJson(
        payload: {'app': 'CashBook', 'amount': 100},
        password: 'pw',
      );
      final raw = encrypted['ciphertext'] as String;
      final flipped = raw.startsWith('A') ? 'B${raw.substring(1)}' : 'A${raw.substring(1)}';

      expect(
        () => BackupEncryptionService.decryptJson(
          encryptedEnvelope: {...encrypted, 'ciphertext': flipped},
          password: 'pw',
        ),
        throwsFormatException,
      );
    });
  });
}
