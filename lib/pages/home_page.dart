import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/motorcycle.dart';
import '../providers/motorcycle_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/empty_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/motorcycle_card.dart';
import '../widgets/search_field.dart';

/// Halaman Katalog.
/// Atas: judul, pencarian, chip kategori, dan "Sorotan arsip" (hasil pertama).
/// Bawah: GridView.builder berisi sisa hasil (W2), dengan pull-to-refresh (W6).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Muat data setelah frame pertama selesai digambar, supaya
    // notifyListeners tidak dipanggil di tengah proses build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MotorcycleProvider>();
      if (provider.status == LoadStatus.initial) provider.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    // watch: halaman digambar ulang setiap provider memanggil notifyListeners.
    final provider = context.watch<MotorcycleProvider>();
    final items = provider.items;
    final showFeatured =
        provider.status == LoadStatus.success && items.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: _Header(provider: provider)),
            if (showFeatured)
              SliverToBoxAdapter(
                child: _Featured(
                  motorcycle: items.first,
                  summary: _resultSummary(provider),
                ),
              ),
          ],
          // AnimatedSwitcher: transisi halus antar state (loading/data/kosong/error).
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _buildBody(provider),
          ),
        ),
      ),
    );
  }

  /// Ringkasan hasil, mis. "15 MOTOR · INGGRIS".
  String _resultSummary(MotorcycleProvider provider) {
    final keyword = provider.searchText.trim();
    final source = keyword.isEmpty
        ? provider.category.label
        : '"${keyword.toUpperCase()}"';
    return '${provider.items.length} MOTOR · $source';
  }

  Widget _buildBody(MotorcycleProvider provider) {
    switch (provider.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingView(key: ValueKey('loading'));
      case LoadStatus.error:
        return _PullToRefresh(
          key: const ValueKey('error'),
          onRefresh: provider.refresh,
          child: AppErrorView(
            message: provider.errorMessage,
            onRetry: provider.load,
          ),
        );
      case LoadStatus.empty:
        final keyword = provider.searchText.trim();
        return _PullToRefresh(
          key: const ValueKey('empty'),
          onRefresh: provider.refresh,
          child: EmptyView(
            title: 'Arsip kosong.',
            message: keyword.isEmpty
                ? 'Tidak ada motor di kategori ini. Coba kategori lain.'
                : 'Tidak ada motor klasik untuk "$keyword". '
                      'Coba nama merek seperti Triumph, BSA, atau Honda.',
          ),
        );
      case LoadStatus.success:
        // Item pertama sudah tampil sebagai Sorotan, grid berisi sisanya.
        return _CatalogGrid(
          key: const ValueKey('grid'),
          items: provider.items.skip(1).toList(),
          onRefresh: provider.refresh,
        );
    }
  }
}

/// Membuat tampilan kosong/error tetap bisa ditarik ke bawah untuk memuat
/// ulang. RefreshIndicator butuh widget yang bisa di-scroll, jadi isinya
/// dibungkus ListView dengan tinggi minimal setinggi layar.
class _PullToRefresh extends StatelessWidget {
  const _PullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        color: AppColors.racingRed,
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(child: child),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.provider});

  final MotorcycleProvider provider;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: textColor, width: 2)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'KlasikMotor',
                  style: AppTextStyles.title.copyWith(
                    fontSize: 22,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Flexible + ellipsis: aman di layar sempit, teks dipotong
              // dengan "…" alih-alih overflow.
              Flexible(
                child: Text(
                  'ARSIP · WIKIPEDIA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.meta.copyWith(
                    color: textColor.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.md,
            AppSpacing.screen,
            0,
          ),
          child: SearchField(
            initialText: provider.searchText,
            onChanged: provider.onSearchChanged,
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screen,
              vertical: AppSpacing.md,
            ),
            itemCount: MotorcycleProvider.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final category = MotorcycleProvider.categories[index];
              final selected =
                  category.id == provider.category.id &&
                  provider.searchText.trim().isEmpty;
              return ChoiceChip(
                label: Text(category.label),
                selected: selected,
                // read: hanya memanggil aksi, tidak perlu mendengar perubahan.
                onSelected: (_) =>
                    context.read<MotorcycleProvider>().selectCategory(category),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured({required this.motorcycle, required this.summary});

  final Motorcycle motorcycle;

  /// Mis. "15 MOTOR · INGGRIS" atau "8 MOTOR · \"TRIUMPH\"".
  final String summary;

  @override
  Widget build(BuildContext context) {
    final mutedColor = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.72);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'SOROTAN ARSIP',
                style: AppTextStyles.meta.copyWith(color: AppColors.racingRed),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.meta.copyWith(color: mutedColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          MotorcycleCard(motorcycle: motorcycle, featured: true),
        ],
      ),
    );
  }
}

class _CatalogGrid extends StatelessWidget {
  const _CatalogGrid({super.key, required this.items, required this.onRefresh});

  final List<Motorcycle> items;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder: jumlah kolom menyesuaikan lebar layar (ponsel/tablet).
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
        final itemWidth =
            (width - AppSpacing.screen * 2 - AppSpacing.lg * (columns - 1)) /
            columns;
        // Tinggi kartu = gambar 4:3 + ruang untuk label meta dan judul.
        final itemHeight = itemWidth * 3 / 4 + 96;

        return RefreshIndicator(
          color: AppColors.racingRed,
          onRefresh: onRefresh,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            // Agar pull-to-refresh tetap bisa walau item sedikit.
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: AppSpacing.lg,
              mainAxisSpacing: AppSpacing.xl,
              mainAxisExtent: itemHeight,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) =>
                MotorcycleCard(motorcycle: items[index]),
          ),
        );
      },
    );
  }
}
