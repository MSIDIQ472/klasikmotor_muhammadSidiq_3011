import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';
import '../services/firebase_auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Profil pengguna, pengaturan tema (shared_preferences), info aplikasi,
/// dan logout Firebase.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.user});

  final UserModel user;

  static const String appVersion = '1.1.0';

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Favoritmu tetap tersimpan di perangkat ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('BATAL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('KELUAR'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    context.read<FavoritesProvider>().clear();
    // Setelah signOut, AuthGate otomatis menampilkan LoginPage.
    await context.read<FirebaseAuthService>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    // Ambil data terbaru (mis. nama yang baru disimpan saat registrasi).
    final current = context.read<FirebaseAuthService>().currentUser ?? user;
    final themeProvider = context.watch<ThemeProvider>();
    final favoriteCount = context.watch<FavoritesProvider>().favorites.length;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xxl,
                AppSpacing.screen,
                AppSpacing.screen,
              ),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: textColor, width: 2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: textColor,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusSmall,
                      ),
                    ),
                    child: Text(
                      current.initial,
                      style: AppTextStyles.headline.copyWith(
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KARTU ANGGOTA',
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.racingRed,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          current.name,
                          style: AppTextStyles.title.copyWith(
                            fontSize: 24,
                            color: textColor,
                          ),
                        ),
                        Text(current.email, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const _SectionTitle('KOLEKSI'),
            _InfoRow(label: 'Motor favorit', value: '$favoriteCount motor'),
            const _SectionTitle('TAMPILAN'),
            // RadioGroup: cara baru Flutter untuk mengelompokkan radio button.
            RadioGroup<ThemeMode>(
              groupValue: themeProvider.mode,
              onChanged: (mode) {
                if (mode != null) context.read<ThemeProvider>().setMode(mode);
              },
              child: const Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text('Terang'),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text('Gelap'),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text('Ikuti sistem'),
                  ),
                ],
              ),
            ),
            const _SectionTitle('TENTANG APLIKASI'),
            const _InfoRow(label: 'Versi', value: appVersion),
            const _InfoRow(label: 'Sumber data', value: 'Wikipedia REST API'),
            const _InfoRow(label: 'Lisensi teks', value: 'CC BY-SA 4.0'),
            const _InfoRow(
              label: 'Font',
              value: 'Fraunces, IBM Plex (OFL 1.1)',
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.racingRed,
                  side: const BorderSide(
                    color: AppColors.racingRed,
                    width: 1.5,
                  ),
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => _confirmLogout(context),
                child: const Text('KELUAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.xl,
        AppSpacing.screen,
        AppSpacing.xs,
      ),
      child: Text(text, style: AppTextStyles.meta),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Row(
        children: [
          Text(label, style: AppTextStyles.body),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
