import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/firebase_auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'login_page.dart' show validateEmail, validatePassword;

/// Halaman daftar akun baru (W7).
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await context.read<FirebaseAuthService>().register(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      // Registrasi berhasil = otomatis login. Tutup halaman ini agar
      // AuthGate di bawahnya (yang kini menampilkan katalog) terlihat.
      if (mounted) Navigator.of(context).pop();
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text(
              'NO. 02 — DAFTAR',
              style: AppTextStyles.meta.copyWith(
                color: AppColors.racingRed,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Buat kartu\nanggota.',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'NAMA PENGGUNA',
                    ),
                    validator: (value) {
                      final name = value?.trim() ?? '';
                      if (name.isEmpty) return 'Nama wajib diisi.';
                      if (name.length < 2) return 'Nama terlalu pendek.';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'EMAIL'),
                    validator: validateEmail,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'PASSWORD'),
                    validator: validatePassword,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _confirmController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'KONFIRMASI PASSWORD',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ulangi password.';
                      }
                      if (value != _passwordController.text) {
                        return 'Konfirmasi password tidak sama.';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                _errorMessage!,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.racingRed,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.ivory,
                      ),
                    )
                  : const Text('DAFTAR'),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Wrap: jika layar sempit atau ukuran font sistem diperbesar,
            // tombol turun ke baris berikutnya alih-alih terpotong.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Sudah punya akun?', style: AppTextStyles.body),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Masuk'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
