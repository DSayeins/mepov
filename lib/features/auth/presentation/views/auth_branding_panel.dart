part of 'auth_screen.dart';

class _AuthBrandingPanel extends StatelessWidget {
  const _AuthBrandingPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF080C12),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          Positioned(
            right: -80,
            bottom: -60,
            child: Text(
              'M',
              style: TextStyle(
                fontSize: 480,
                fontWeight: FontWeight.w800,
                color: Colors.white.withValues(alpha: 0.025),
                height: 1,
                letterSpacing: -24,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(52),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const Spacer(flex: 2),
                _buildHero(),
                const Spacer(flex: 3),
                _buildFeatures(),
                const SizedBox(height: AppSpacing.xxl),
                _buildFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.accent, AppColors.gradientSecondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          alignment: Alignment.center,
          child: const Text(
            'M',
            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -1),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          AppTexts.appName.toUpperCase(),
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 3.5),
        ),
      ],
    );
  }

  Widget _buildHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 36, height: 2, color: AppColors.accent),
        const SizedBox(height: AppSpacing.xl),
        Text(
          AppTexts.authBrandingHeadline,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 46,
            fontWeight: FontWeight.w700,
            height: 1.08,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          AppTexts.appSubtitle,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 14, height: 1.6, letterSpacing: 0.2),
        ),
      ],
    );
  }

  Widget _buildFeatures() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _FeatureItem(number: '01', text: AppTexts.authFeature1),
        SizedBox(height: AppSpacing.lg),
        _FeatureItem(number: '02', text: AppTexts.authFeature2),
        SizedBox(height: AppSpacing.lg),
        _FeatureItem(number: '03', text: AppTexts.authFeature3),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: double.infinity, height: 0.5, color: Colors.white.withValues(alpha: 0.1)),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppTexts.copyright,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 11, letterSpacing: 0.3),
        ),
      ],
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          number,
          style: const TextStyle(
            color: AppColors.accent,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Container(width: 20, height: 0.5, color: Colors.white24),
        const SizedBox(width: AppSpacing.md),
        Text(text, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 13, letterSpacing: 0.1)),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.04);
    const spacing = 36.0;

    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
