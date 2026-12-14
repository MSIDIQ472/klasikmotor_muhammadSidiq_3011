import 'package:material_ui/material_ui.dart';

import '../models/motorcycle.dart';
import '../pages/motorcycle_detail_page.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'favorite_button.dart';
import 'network_motor_image.dart';

/// Kartu satu motor di katalog.
/// [featured] = true untuk "Sorotan arsip" (lebar penuh, judul besar).
class MotorcycleCard extends StatelessWidget {
  const MotorcycleCard({
    super.key,
    required this.motorcycle,
    this.featured = false,
  });

  final Motorcycle motorcycle;
  final bool featured;

  /// Tag Hero harus sama di kartu dan di halaman detail (W6).
  static String heroTag(String key) => 'motor-image-$key';

  void _openDetail(BuildContext context) {
    // Data dikirim lewat constructor (W1).
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MotorcycleDetailPage(motorcycle: motorcycle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final metaColor = Theme.of(context).brightness == Brightness.light
        ? AppColors.oliveInk
        : AppColors.vintageGrey;
    final description = motorcycle.displayDescription;

    return InkWell(
      onTap: () => _openDetail(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Hero(
                tag: heroTag(motorcycle.key),
                child: NetworkMotorImage(
                  // Thumbnail API hanya 60 px; minta versi lebih besar,
                  // dengan thumbnail asli sebagai cadangan.
                  url: motorcycle.thumbnailUrlWithWidth(featured ? 960 : 330),
                  fallbackUrl: motorcycle.thumbnailUrl,
                  semanticLabel: 'Foto ${motorcycle.title}',
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: FavoriteButton(motorcycle: motorcycle),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (description != null)
            Text(
              description.toUpperCase(),
              maxLines: featured ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.meta.copyWith(
                color: metaColor,
                fontSize: featured ? 11 : 10,
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            motorcycle.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (featured ? AppTextStyles.headline : AppTextStyles.title)
                .copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
