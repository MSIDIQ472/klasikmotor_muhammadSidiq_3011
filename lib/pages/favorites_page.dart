import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/motorcycle.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/empty_widget.dart';
import '../widgets/network_motor_image.dart';
import 'motorcycle_detail_page.dart';

/// Daftar favorit dari SQLite (W5), geser ke kiri untuk menghapus (W6).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  /// Menghapus favorit lalu menampilkan SnackBar dengan tombol BATALKAN.
  void _remove(BuildContext context, Motorcycle motorcycle) {
    final favorites = context.read<FavoritesProvider>();
    favorites.remove(motorcycle.key);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${motorcycle.title} dihapus dari favorit'),
          action: SnackBarAction(
            label: 'BATALKAN',
            onPressed: () => favorites.add(motorcycle),
          ),
        ),
      );
  }

  Future<void> _confirmRemoveAll(BuildContext context, int count) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus semua favorit?'),
        content: Text('$count motor akan dihapus dari koleksimu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('BATAL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('HAPUS SEMUA'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<FavoritesProvider>().removeAll();
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final favorites = favoritesProvider.favorites;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xxl,
                AppSpacing.screen,
                AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: textColor, width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KOLEKSI PRIBADI',
                    style: AppTextStyles.meta.copyWith(
                      color: AppColors.racingRed,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Favorit',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      if (favorites.length > 1)
                        IconButton(
                          tooltip: favoritesProvider.sortByTitle
                              ? 'Urutkan dari yang terbaru'
                              : 'Urutkan A–Z',
                          icon: Icon(
                            favoritesProvider.sortByTitle
                                ? Icons.schedule
                                : Icons.sort_by_alpha,
                          ),
                          onPressed: () =>
                              context.read<FavoritesProvider>().toggleSort(),
                        ),
                      if (favorites.isNotEmpty)
                        IconButton(
                          tooltip: 'Hapus semua favorit',
                          icon: const Icon(Icons.delete_sweep_outlined),
                          onPressed: () =>
                              _confirmRemoveAll(context, favorites.length),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${favorites.length} MOTOR TERSIMPAN · GESER KIRI UNTUK HAPUS',
                    style: AppTextStyles.meta.copyWith(
                      color: textColor.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: favorites.isEmpty
                  ? const EmptyView(
                      title: 'Arsip kosong.',
                      message: 'Ketuk ikon hati di katalog untuk menyimpan motor favoritmu.',
                    )
                  : ListView.builder(
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final motorcycle = favorites[index];
                        return Dismissible(
                          key: ValueKey(motorcycle.key),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: AppColors.racingRed,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(
                              right: AppSpacing.screen,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.ivory,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'HAPUS',
                                  style: AppTextStyles.button.copyWith(
                                    color: AppColors.ivory,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          onDismissed: (_) => _remove(context, motorcycle),
                          child: _FavoriteRow(
                            motorcycle: motorcycle,
                            onRemove: () => _remove(context, motorcycle),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteRow extends StatelessWidget {
  const _FavoriteRow({required this.motorcycle, required this.onRemove});

  final Motorcycle motorcycle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MotorcycleDetailPage(motorcycle: motorcycle),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screen,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: textColor.withValues(alpha: 0.15)),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                child: NetworkMotorImage(
                  url: motorcycle.thumbnailUrlWithWidth(250),
                  fallbackUrl: motorcycle.thumbnailUrl,
                  semanticLabel: 'Foto ${motorcycle.title}',
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (motorcycle.displayDescription != null)
                      Text(
                        motorcycle.displayDescription!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.meta.copyWith(
                          fontSize: 10,
                          color: textColor.withValues(alpha: 0.72),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      motorcycle.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(color: textColor),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus ${motorcycle.title} dari favorit',
                onPressed: onRemove,
                icon: const Icon(Icons.favorite, color: AppColors.racingRed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
