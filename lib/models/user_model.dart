import 'package:firebase_auth/firebase_auth.dart';

/// Data pengguna yang dibutuhkan UI (halaman Profil).
/// Dibuat dari objek User milik Firebase agar halaman tidak bergantung
/// langsung pada package firebase_auth.
class UserModel {
  const UserModel({
    required this.uid,
    required this.email,
    this.displayName,
  });

  final String uid;
  final String email;
  final String? displayName;

  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  /// Nama untuk ditampilkan: display name, atau bagian depan email.
  String get name {
    final display = displayName;
    if (display != null && display.trim().isNotEmpty) return display.trim();
    return email.split('@').first;
  }

  /// Huruf pertama nama, untuk kotak inisial di halaman Profil.
  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
}
