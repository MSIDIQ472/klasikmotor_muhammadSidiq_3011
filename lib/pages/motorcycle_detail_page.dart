import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/motorcycle.dart';
import '../models/motorcycle_detail.dart';
import '../providers/motorcycle_provider.dart';
import '../services/wikipedia_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/favorite_button.dart';
import '../widgets/motorcycle_card.dart';
import '../widgets/network_motor_image.dart';

/// Halaman detail. Menerima objek [motorcycle] lewat constructor (W1),
/// lalu memuat ringkasan artikel dari endpoint summary.
class MotorcycleDetailPage extends StatefulWidget {
  const MotorcycleDetailPage({super.key, required this.motorcycle});

  final Motorcycle motorcycle;

  @override
  State<MotorcycleDetailPage> createState() => _MotorcycleDetailPageState();
}

class _MotorcycleDetailPageState extends State<MotorcycleDetailPage> {
  late Future<MotorcycleDetail> _detailFuture;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() {
    _detailFuture = context.read<MotorcycleProvider>().fetchDetail(
      widget.motorcycle.key,
    );
  }

  Future<void> _openArticle(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka browser.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final motorcycle = widget.motorcycle;

    return Scaffold(
      body: FutureBuilder<MotorcycleDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          final detail = snapshot.data;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    Hero(
                      tag: MotorcycleCard.heroTag(motorcycle.key),
                      child: NetworkMotorImage(
                        url:
                            detail?.imageUrl ??
                            motorcycle.thumbnailUrlWithWidth(960),
                        fallbackUrl: motorcycle.thumbnailUrl,
                        semanticLabel: 'Foto ${motorcycle.title}',
                        borderRadius: 0,
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Material(
                              color: AppColors.ivory,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(AppSpacing.radiusSmall),
                                ),
                              ),
                              child: IconButton(
                                tooltip: 'Kembali',
                                color: AppColors.charcoal,
                                icon: const Icon(Icons.arrow_back),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            const Spacer(),
                            FavoriteButton(motorcycle: motorcycle),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
                sliver: SliverList.list(
                  children: [
                    if (motorcycle.displayDescription != null)
                      Text(
                        motorcycle.displayDescription!.toUpperCase(),
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.racingRed,
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      motorcycle.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _MetaLine(lastUpdated: detail?.lastUpdated),
                    const SizedBox(height: AppSpacing.lg),
                    _buildSummary(snapshot),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Bagian ringkasan: loading, error (dengan coba lagi), atau isi.
  Widget _buildSummary(AsyncSnapshot<MotorcycleDetail> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: LinearProgressIndicator(
          minHeight: 2,
          color: AppColors.racingRed,
        ),
      );
    }

    if (snapshot.hasError) {
      final error = snapshot.error;
      final message = error is WikipediaException
          ? error.message
          : 'Gagal memuat artikel.';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => setState(_loadDetail),
            icon: const Icon(Icons.refresh),
            label: const Text('COBA LAGI'),
          ),
        ],
      );
    }

    final detail = snapshot.data!;
    final extract = detail.extract.isEmpty
        ? widget.motorcycle.excerpt
        : detail.extract;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DropCapText(extract),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Teks ringkasan dari Wikipedia, lisensi CC BY-SA 4.0. '
          'Spesifikasi teknis tidak ditampilkan karena tidak tersedia di API.',
          style: AppTextStyles.bodySmall.copyWith(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: () => _openArticle(detail.articleUrl),
          icon: const Icon(Icons.open_in_new),
          label: const Text('BACA ARTIKEL LENGKAP'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: () => _copyLink(detail.articleUrl),
          icon: const Icon(Icons.link),
          label: const Text('SALIN TAUTAN'),
        ),
      ],
    );
  }

  /// Menyalin tautan artikel agar bisa dibagikan lewat aplikasi lain.
  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Tautan artikel disalin.')));
  }
}

/// Baris meta "WIKIPEDIA · EN | DIPERBARUI 30 NOV 2026" di antara dua garis.
class _MetaLine extends StatelessWidget {
  const _MetaLine({this.lastUpdated});

  final DateTime? lastUpdated;

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
  ];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final date = lastUpdated?.toLocal();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: color),
          bottom: BorderSide(color: color.withValues(alpha: 0.15)),
        ),
      ),
      child: Row(
        children: [
          Text(
            'WIKIPEDIA · EN',
            style: AppTextStyles.meta.copyWith(color: color),
          ),
          const Spacer(),
          if (date != null)
            Text(
              'DIPERBARUI ${date.day} ${_months[date.month - 1]} ${date.year}',
              style: AppTextStyles.meta.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}

/// Paragraf dengan huruf pertama besar berwarna merah (gaya majalah).
class _DropCapText extends StatelessWidget {
  const _DropCapText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    final color = Theme.of(context).colorScheme.onSurface;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: text[0],
            style: AppTextStyles.display.copyWith(
              color: AppColors.racingRed,
              fontSize: 44,
              height: 1,
            ),
          ),
          TextSpan(text: text.substring(1)),
        ],
      ),
      style: AppTextStyles.body.copyWith(color: color, height: 1.6),
    );
  }
}
