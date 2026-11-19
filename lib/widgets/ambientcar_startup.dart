import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/ambientcar_theme.dart';

class AmbientCarStartup extends StatefulWidget {
  const AmbientCarStartup({
    super.key,
    required this.child,
    this.ready,
    this.duration = const Duration(milliseconds: 3200),
  });

  final Widget child;
  final Future<bool>? ready;
  final Duration duration;

  @override
  State<AmbientCarStartup> createState() => _AmbientCarStartupState();
}

class _AmbientCarStartupState extends State<AmbientCarStartup>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _showSplash = true;
  bool _ready = false;
  bool _firstFramePainted = false;
  bool _animationStarted = false;
  bool _pausedForBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleAnimationStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _firstFramePainted = true;
        _startAnimationWhenReady();
      }
    });
    final ready = widget.ready;
    if (ready == null) {
      _ready = true;
    } else {
      ready.then((_) {
        if (!mounted) return;
        _ready = true;
        _startAnimationWhenReady();
      }, onError: (Object error, StackTrace stackTrace) {
        debugPrint('Błąd przygotowania animacji startowej: $error');
        if (!mounted) return;
        _ready = true;
        _startAnimationWhenReady();
      });
    }
  }

  void _startAnimationWhenReady() {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    if (!_ready ||
        !_firstFramePainted ||
        _animationStarted ||
        !_showSplash ||
        (lifecycleState != null &&
            lifecycleState != AppLifecycleState.resumed)) {
      return;
    }
    _animationStarted = true;
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && _showSplash) {
      setState(() => _showSplash = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_pausedForBackground) {
        _pausedForBackground = false;
        _controller.forward();
      } else {
        _startAnimationWhenReady();
      }
    } else if (_controller.isAnimating &&
        (state == AppLifecycleState.inactive ||
            state == AppLifecycleState.hidden ||
            state == AppLifecycleState.paused)) {
      _controller.stop(canceled: false);
      _pausedForBackground = true;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeStatusListener(_handleAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_showSplash)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => IgnorePointer(
                child: Opacity(
                  opacity: 1 -
                      Curves.easeIn.transform(
                        ((_controller.value - 0.92) / 0.08).clamp(0, 1),
                      ),
                  child: _SplashArtwork(progress: _controller.value),
                ),
              ),
            ),
        ],
      );
}

class _SplashArtwork extends StatelessWidget {
  const _SplashArtwork({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final entrance =
        Curves.easeOutBack.transform((progress / 0.42).clamp(0, 1));
    final logoOpacity = 0.24 +
        0.76 * Curves.easeOutCubic.transform((progress / 0.22).clamp(0, 1));
    return ColoredBox(
      color: AmbientCarTheme.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _AmbientLightPainter(progress)),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    key: const ValueKey('ambientcar-startup-logo'),
                    scale: 0.74 + entrance * 0.26,
                    child: Opacity(
                      opacity: logoOpacity,
                      child: SvgPicture.asset(
                        'assets/ambientcar-logo.svg',
                        width: 250,
                        height: 156,
                        fit: BoxFit.contain,
                        semanticsLabel: 'AmbientCar',
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),
                  Text(
                    'ŚWIATŁO, KTÓRE TWORZY ATMOSFERĘ',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AmbientCarTheme.lightGold,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 148,
                    height: 2,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: math.max(0.08, progress),
                        child: const ColoredBox(
                          color: AmbientCarTheme.gold,
                          child: SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientLightPainter extends CustomPainter {
  const _AmbientLightPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.47);
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AmbientCarTheme.gold.withOpacity(0.15 + pulse * 0.08),
          AmbientCarTheme.gold.withOpacity(0.045),
          Colors.transparent,
        ],
        stops: const [0, 0.42, 1],
      ).createShader(
          Rect.fromCircle(center: center, radius: size.width * 0.72));
    canvas.drawCircle(center, size.width * 0.72, glow);

    final orbitRadius = math.min(size.width * 0.4, 154.0);
    final orbit = Rect.fromCircle(center: center, radius: orbitRadius);
    canvas.drawCircle(
      center,
      orbitRadius,
      Paint()
        ..color = AmbientCarTheme.gold.withOpacity(0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final sweep = Curves.easeInOutCubic.transform(progress);
    canvas.drawArc(
      orbit,
      -math.pi / 2,
      math.pi * 2 * sweep,
      false,
      Paint()
        ..color = AmbientCarTheme.lightGold.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    final sparkAngle = -math.pi / 2 + math.pi * 2 * sweep;
    final spark = center +
        Offset(math.cos(sparkAngle), math.sin(sparkAngle)) * orbitRadius;
    canvas.drawCircle(
      spark,
      4 + pulse * 2,
      Paint()
        ..color = AmbientCarTheme.lightGold.withOpacity(0.95)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    final y = size.height * 0.67;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          AmbientCarTheme.gold.withOpacity(0.25),
          AmbientCarTheme.lightGold.withOpacity(0.8),
          AmbientCarTheme.gold.withOpacity(0.25),
          Colors.transparent,
        ],
        stops: [
          0,
          (progress * 0.7).clamp(0.05, 0.7),
          (progress * 0.7 + 0.15).clamp(0.2, 0.9),
          (progress * 0.7 + 0.3).clamp(0.3, 0.98),
          1,
        ],
      ).createShader(Rect.fromLTWH(0, y - 1, size.width, 2));
    canvas.drawLine(
        Offset(size.width * 0.12, y), Offset(size.width * 0.88, y), line);
  }

  @override
  bool shouldRepaint(_AmbientLightPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
