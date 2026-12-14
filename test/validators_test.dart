import 'package:flutter_test/flutter_test.dart';
import 'package:klasikmotor_3011/pages/login_page.dart';

/// Unit test validator form Login/Register.
void main() {
  group('validateEmail', () {
    test('kosong → pesan wajib diisi', () {
      expect(validateEmail(''), 'Email wajib diisi.');
      expect(validateEmail(null), 'Email wajib diisi.');
    });

    test('format salah → pesan format', () {
      expect(validateEmail('sidiq'), 'Format email tidak valid.');
      expect(validateEmail('sidiq@mail'), 'Format email tidak valid.');
    });

    test('format benar → null (lolos)', () {
      expect(validateEmail('sidiq@student.unand.ac.id'), isNull);
      expect(validateEmail('  nama@email.com  '), isNull); // spasi diabaikan
    });
  });

  group('validatePassword', () {
    test('kurang dari 6 karakter ditolak', () {
      expect(validatePassword('12345'), 'Password minimal 6 karakter.');
    });

    test('6 karakter atau lebih diterima', () {
      expect(validatePassword('123456'), isNull);
    });
  });
}
