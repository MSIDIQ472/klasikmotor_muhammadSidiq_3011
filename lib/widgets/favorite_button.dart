import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/motorcycle.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Tombol hati yang dipakai di kartu katalog dan halaman detail.
///
/// - context.watch → ikon ikut berubah saat favorit berubah di halaman lain (W3).
/// - context.read  → memanggil aksi toggle.
/// - AnimatedScale → animasi implicit "membesar sebentar" saat ditekan (W6).
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.motorcycle,
    this.filled = true,
  });

  final Motorcycle motorcycle;

  /// true: tombol berlatar gading (di atas foto).
  final bool filled;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  double _scale = 1;

  Future<void> _onPressed() async {
    final favorites = context.read<FavoritesProvider>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final title = widget.motorcycle.title;
    final wasFavorite = favorites.isFavorite(widget.motorcycle.key);

    setState(() => _scale = 1.25);
    await favorites.toggle(widget.motorcycle);
    if (mounted) setState(() => _scale = 1);

    // Pesan singkat agar pengguna tahu aksinya berhasil.
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            wasFavorite
                ? '$title dihapus dari favorit'
                : '$title ditambahkan ke favorit',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(
      widget.motorcycle.key,
    );

    return Material(
      color: widget.filled ? AppColors.ivory : Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSmall)),
      ),
      child: IconButton(
        tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
        onPressed: _onPressed,
        icon: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 180),
          child: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? AppColors.racingRed : AppColors.charcoal,
          ),
        ),
      ),
    );
  }
}
