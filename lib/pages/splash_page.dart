import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Halaman pembuka dengan animasi explicit (W6):
/// logo fade-in, judul naik 16 dp, garis merah memanjang.
/// Setelah selesai, pindah ke AuthGate yang memeriksa status login.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  // Tiap elemen memakai bagian waktu (Interval) yang berbeda.
  late final Animation<double> _logoOpacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
  );
  late final Animation<Offset> _titleOffset = Tween<Offset>(
    begin: const Offset(0, 0.3),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
  ));
  late final Animation<double> _lineWidth = Tween<double>(begin: 0, end: 96)
      .animate(CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 1, curve: Curves.easeOutCubic),
  ));

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted) Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeTransition(
                opacity: _logoOpacity,
                child: Image.asset('assets/images/logo_klasikmotor.png', width: 72),
              ),
              const SizedBox(height: AppSpacing.xl),
              SlideTransition(
                position: _titleOffset,
                child: FadeTransition(
                  opacity: _logoOpacity,
                  child: Text(
                    'Klasik\nMotor',
                    style: AppTextStyles.display.copyWith(
                      color: AppColors.charcoal,
                      fontSize: 44,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AnimatedBuilder(
                animation: _lineWidth,
                builder: (context, _) => Container(
                  width: _lineWidth.value,
                  height: 3,
                  color: AppColors.racingRed,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'ARSIP MOTOR KLASIK',
                style: AppTextStyles.meta.copyWith(color: AppColors.oliveInk, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
