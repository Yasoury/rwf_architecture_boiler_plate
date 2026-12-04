import 'dart:math' as math;

import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:splash/src/l10n/splash_localizations.dart';
import 'package:splash/src/splash_cubit.dart';

/// Shown while the app starts up. The main app's router decides when and where
/// to move on, so this screen has no navigation callbacks.
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SplashCubit>(
      create: (_) => SplashCubit(),
      child: const SplashView(),
    );
  }
}

@visibleForTesting
class SplashView extends StatelessWidget {
  const SplashView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: WonderTheme.of(context).primaryColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: _AnimatedLogo(
                  size: size.width / 1.5,
                ),
              ),
            ),
            SizedBox(
              width: size.width / 2.5,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: BlocBuilder<SplashCubit, SplashState>(
                  builder: (context, state) {
                    final version = state.version;
                    return Text(
                      version == null
                          ? ''
                          : SplashLocalizations.of(context).poweredBy(version),
                      style: TextStyle(
                        fontSize: size.width * .03,
                      ),
                      textAlign: TextAlign.center,
                    );
                  },
                ),
              ),
            ),
            SizedBox(
              height: size.height * .12,
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedLogo extends StatelessWidget {
  const _AnimatedLogo({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: size),
      duration: const Duration(seconds: 2),
      curve: Curves.fastOutSlowIn,
      builder: (context, animatedSize, child) {
        return SizedBox.square(
          dimension: animatedSize,
          child: child,
        );
      },
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: _LoadingRings(),
      ),
    );
  }
}

/// Three arcs turning at different speeds, drawn in the theme's accent colour.
/// Fills whatever square it is given, so it scales with [_AnimatedLogo].
class _LoadingRings extends StatefulWidget {
  const _LoadingRings();

  @override
  State<_LoadingRings> createState() => _LoadingRingsState();
}

class _LoadingRingsState extends State<_LoadingRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _LoadingRingsPainter(
          progress: _controller,
          color: WonderTheme.of(context).accentColor,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _LoadingRingsPainter extends CustomPainter {
  _LoadingRingsPainter({
    required this.progress,
    required this.color,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  // Whole turns per loop, so the animation repeats without a jump. A negative
  // value turns the ring the other way.
  static const _turnsPerLoop = [1, -2, 3];
  static const _opacities = [1.0, 0.6, 0.3];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.shortestSide / 2;
    final strokeWidth = outerRadius * 0.09;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    for (var ring = 0; ring < _turnsPerLoop.length; ring++) {
      final radius = outerRadius * (1 - ring * 0.27) - strokeWidth / 2;
      final startAngle = 2 * math.pi * progress.value * _turnsPerLoop[ring];
      paint.color = color.withValues(alpha: _opacities[ring]);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        math.pi * 1.25,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LoadingRingsPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}
