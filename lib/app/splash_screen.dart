import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'theme.dart';

final _splashDelayProvider = FutureProvider.autoDispose<void>((ref) async {
  final completer = Completer<void>();
  final timer = Timer(const Duration(milliseconds: 1400), completer.complete);
  ref.onDispose(() {
    timer.cancel();
    if (!completer.isCompleted) completer.complete();
  });
  await completer.future;
});

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      ref.listen(_splashDelayProvider, (previous, next) {
        if (next is AsyncData<void>) context.go('/');
      });
      return Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bagSize = math.min(constraints.maxWidth * 0.58, 250.0);
            return Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _SplashWavesPainter()),
                ),
                Positioned(
                  left: constraints.maxWidth * 0.16,
                  top: constraints.maxHeight * 0.20,
                  child: const _DecorationIcon(Icons.sell_rounded, size: 42),
                ),
                Positioned(
                  right: constraints.maxWidth * 0.17,
                  top: constraints.maxHeight * 0.19,
                  child: const _DecorationIcon(
                    Icons.card_giftcard_rounded,
                    size: 46,
                  ),
                ),
                Positioned(
                  left: constraints.maxWidth * 0.09,
                  top: constraints.maxHeight * 0.38,
                  child: const _DecorationIcon(
                    Icons.headphones_rounded,
                    size: 46,
                  ),
                ),
                Positioned(
                  right: constraints.maxWidth * 0.11,
                  top: constraints.maxHeight * 0.38,
                  child: const _DecorationIcon(
                    Icons.checkroom_rounded,
                    size: 48,
                  ),
                ),
                Positioned(
                  right: constraints.maxWidth * 0.22,
                  top: constraints.maxHeight * 0.29,
                  child: const _DecorationIcon(
                    Icons.auto_awesome_rounded,
                    size: 28,
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: Column(
                      children: [
                        const Spacer(flex: 4),
                        _ShoppingBagIllustration(size: bagSize),
                        SizedBox(height: constraints.maxHeight * 0.045),
                        const _BrandName(),
                        const SizedBox(height: 8),
                        const _BrandUnderline(),
                        const SizedBox(height: 18),
                        Text(
                          'Shop More. Live Better.',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: AppTheme.ink,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 0.2,
                              ),
                        ),
                        const Spacer(flex: 2),
                        const SizedBox(
                          width: 42,
                          height: 42,
                          child: CircularProgressIndicator(
                            strokeWidth: 5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.lime,
                            ),
                            backgroundColor: Color(0xFFEAF7C5),
                          ),
                        ),
                        const Spacer(flex: 3),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

class _BrandName extends StatelessWidget {
  const _BrandName();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'ShopSmart',
    child: ExcludeSemantics(
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            letterSpacing: -2.5,
            height: 1,
          ),
          children: const [
            TextSpan(
              text: 'Shop',
              style: TextStyle(color: AppTheme.ink),
            ),
            TextSpan(
              text: 'Smart',
              style: TextStyle(color: AppTheme.lime),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BrandUnderline extends StatelessWidget {
  const _BrandUnderline();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    height: 13,
    child: CustomPaint(painter: _UnderlinePainter()),
  );
}

class _ShoppingBagIllustration extends StatelessWidget {
  const _ShoppingBagIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size * 0.96,
          height: size * 0.96,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xFFEFFDCC), Color(0x00E8F8BC)],
            ),
          ),
        ),
        Positioned(
          top: size * 0.28,
          left: size * 0.08,
          right: size * 0.08,
          bottom: size * 0.03,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.10),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFD4FF38),
                  Color(0xFFA8E900),
                  Color(0xFF95D900),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lime.withValues(alpha: 0.30),
                  blurRadius: 28,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.shopping_cart_rounded,
                size: size * 0.48,
                color: Colors.white,
                shadows: const [
                  Shadow(
                    color: Color(0x55647A0A),
                    offset: Offset(0, 3),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: size * 0.03,
          left: size * 0.26,
          right: size * 0.26,
          height: size * 0.48,
          child: CustomPaint(painter: _BagHandlePainter()),
        ),
        Positioned(
          top: size * 0.35,
          right: size * 0.08,
          child: const _MotionMarks(),
        ),
      ],
    ),
  );
}

class _MotionMarks extends StatelessWidget {
  const _MotionMarks();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final angle in const [-0.18, 0.02, 0.22])
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Transform.rotate(
            angle: angle,
            child: Container(
              width: 7,
              height: 25,
              decoration: BoxDecoration(
                color: const Color(0xFFA5DF00),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
    ],
  );
}

class _DecorationIcon extends StatelessWidget {
  const _DecorationIcon(this.icon, {required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: size, color: AppTheme.lime.withValues(alpha: 0.45));
}

class _SplashWavesPainter extends CustomPainter {
  const _SplashWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final topWave = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.64, 0)
      ..cubicTo(
        size.width * 0.52,
        size.height * 0.12,
        size.width * 0.16,
        size.height * 0.05,
        0,
        size.height * 0.23,
      )
      ..close();
    paint.color = const Color(0xFFD2FF39);
    canvas.drawPath(topWave, paint);

    final topHighlight = Path()
      ..moveTo(0, size.height * 0.17)
      ..cubicTo(
        size.width * 0.16,
        size.height * 0.03,
        size.width * 0.55,
        size.height * 0.10,
        size.width * 0.76,
        0,
      )
      ..lineTo(size.width * 0.87, 0)
      ..cubicTo(
        size.width * 0.59,
        size.height * 0.17,
        size.width * 0.20,
        size.height * 0.10,
        0,
        size.height * 0.31,
      )
      ..close();
    paint.color = const Color(0xFFEFFDCC);
    canvas.drawPath(topHighlight, paint);

    final bottomWave = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width * 0.38, size.height)
      ..cubicTo(
        size.width * 0.53,
        size.height * 0.89,
        size.width * 0.82,
        size.height * 0.94,
        size.width,
        size.height * 0.75,
      )
      ..close();
    paint.color = const Color(0xFFC7F52A);
    canvas.drawPath(bottomWave, paint);

    final bottomHighlight = Path()
      ..moveTo(size.width * 0.24, size.height)
      ..cubicTo(
        size.width * 0.43,
        size.height * 0.86,
        size.width * 0.77,
        size.height * 0.91,
        size.width,
        size.height * 0.70,
      )
      ..lineTo(size.width, size.height * 0.80)
      ..cubicTo(
        size.width * 0.80,
        size.height * 0.98,
        size.width * 0.48,
        size.height * 0.91,
        size.width * 0.34,
        size.height,
      )
      ..close();
    paint.color = const Color(0xFFEFFDCC);
    canvas.drawPath(bottomHighlight, paint);
  }

  @override
  bool shouldRepaint(covariant _SplashWavesPainter oldDelegate) => false;
}

class _BagHandlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final handle = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * 0.05, size.height * 0.88)
      ..cubicTo(
        size.width * 0.02,
        size.height * 0.04,
        size.width * 0.98,
        size.height * 0.04,
        size.width * 0.95,
        size.height * 0.88,
      );
    canvas.drawPath(path, handle);
    final studs = Paint()..color = const Color(0xFF8A9700);
    canvas.drawCircle(Offset(size.width * 0.05, size.height * 0.88), 4, studs);
    canvas.drawCircle(Offset(size.width * 0.95, size.height * 0.88), 4, studs);
  }

  @override
  bool shouldRepaint(covariant _BagHandlePainter oldDelegate) => false;
}

class _UnderlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(0, size.height * 0.95)
      ..quadraticBezierTo(
        size.width * 0.5,
        -size.height * 0.8,
        size.width,
        size.height * 0.95,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _UnderlinePainter oldDelegate) => false;
}
