import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import 'login_page.dart';
import 'main_shell.dart';

/// Penjaga akses (W7). Mendengarkan authStateChanges dari Firebase:
/// - belum login → LoginPage
/// - sudah login → MainShell (Katalog, Favorit, Profil)
/// Karena dipilih otomatis oleh stream, halaman utama tidak bisa dibuka
/// tanpa login, dan saat logout aplikasi otomatis kembali ke Login.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.read<FirebaseAuthService>();

    return StreamBuilder<UserModel?>(
      stream: authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snapshot.data;
        if (user == null) return const LoginPage();
        // key: uid → jika akun berganti, MainShell dibuat ulang dari awal.
        return MainShell(key: ValueKey(user.uid), user: user);
      },
    );
  }
}
