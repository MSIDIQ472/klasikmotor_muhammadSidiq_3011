import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Gambar motor dari internet dengan rasio 4:3 (W2).
///
/// - [url] null → langsung tampil placeholder "TIDAK ADA FOTO".
/// - loadingBuilder → kotak polos + garis progres tipis saat mengunduh.
/// - errorBuilder → coba [fallbackUrl] (mis. thumbnail asli 60 px);
///   jika itu juga gagal, tampil placeholder.
class NetworkMotorImage extends StatelessWidget {
  const NetworkMotorImage({
    super.key,
    required this.url,
    this.fallbackUrl,
    this.borderRadius = AppSpacing.radiusImage,
    this.semanticLabel,
  });

  final String? url;
  final String? fallbackUrl;
  final double borderRadius;

  /// Teks untuk pembaca layar (TalkBack), mis. "Foto BSA Gold Star".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: AppSpacing.imageAspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: _buildImage(url, fallbackUrl),
      ),
    );
  }

  Widget _buildImage(String? imageUrl, String? nextFallback) {
    if (imageUrl == null) return const _NoPhoto();

    return Image.network(
      imageUrl,
      semanticLabel: semanticLabel,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child; // selesai diunduh
        final total = progress.expectedTotalBytes;
        return Container(
          color: AppColors.paperShade,
          alignment: Alignment.bottomCenter,
          child: LinearProgressIndicator(
            minHeight: 2,
            value: total == null
                ? null
                : progress.cumulativeBytesLoaded / total,
            color: AppColors.racingRed,
            backgroundColor: Colors.transparent,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        // Jika URL cadangan berbeda, coba sekali lagi dengan URL itu.
        if (nextFallback != null && nextFallback != imageUrl) {
          return _buildImage(nextFallback, null);
        }
        return const _NoPhoto();
      },
    );
  }
}

/// Placeholder saat artikel tidak punya foto atau foto gagal dimuat.
class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.charcoal,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.image_outlined,
            color: AppColors.vintageGrey,
            size: 28,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'TIDAK ADA FOTO',
            style: AppTextStyles.meta.copyWith(
              color: AppColors.ivory,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
