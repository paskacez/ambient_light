import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../protocol/zycl_protocol.dart';
import '../theme/ambientcar_theme.dart';

class AmbientCarInteriorDiagram extends StatelessWidget {
  const AmbientCarInteriorDiagram({
    super.key,
    required this.color,
    this.selectedBrightnessChannel,
    this.onBrightnessChannelSelected,
    this.compact = false,
  });

  final Color color;
  final ZyclBrightnessChannel? selectedBrightnessChannel;
  final ValueChanged<ZyclBrightnessChannel>? onBrightnessChannelSelected;
  final bool compact;

  static const _channels = [
    (ZyclBrightnessChannel.dashboard, 'Deska'),
    (ZyclBrightnessChannel.doors, 'Drzwi'),
    (ZyclBrightnessChannel.feet, 'Nogi'),
  ];

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _orientationLabel(context, 'PRZÓD'),
                SizedBox(
                  width: compact ? 140 : 176,
                  height: compact ? 180 : 227,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final diagramSize =
                          Size(constraints.maxWidth, constraints.maxHeight);
                      return Semantics(
                        label: 'Widok wnętrza samochodu z góry',
                        hint: onBrightnessChannelSelected == null
                            ? 'Podgląd oświetlenia'
                            : 'Dotknij podświetlonej sekcji, aby wybrać kanał jasności',
                        child: GestureDetector(
                          key: const ValueKey('ambientcar-interior-diagram'),
                          behavior: HitTestBehavior.opaque,
                          onTapUp: onBrightnessChannelSelected == null
                              ? null
                              : (details) {
                                  final channel = _channelAt(
                                      details.localPosition, diagramSize);
                                  if (channel != null) {
                                    onBrightnessChannelSelected!(channel);
                                  }
                                },
                          child: CustomPaint(
                            painter: _InteriorPainter(
                                color, selectedBrightnessChannel),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                _orientationLabel(context, 'TYŁ'),
              ],
            ),
          ),
          if (onBrightnessChannelSelected != null) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (channel, label) in _channels)
                  ChoiceChip(
                    label: Text(label),
                    selected: selectedBrightnessChannel == channel,
                    onSelected: (_) => onBrightnessChannelSelected!(channel),
                  ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final (_, label) in _channels)
                  Chip(
                    avatar: Icon(
                      Icons.light_mode_outlined,
                      size: 15,
                      color: AmbientCarTheme.gold,
                    ),
                    label: Text(label),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ],
      );

  Widget _orientationLabel(BuildContext context, String label) => Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AmbientCarTheme.muted,
              letterSpacing: 1.5,
              fontSize: 9,
            ),
      );

  static ZyclBrightnessChannel? _channelAt(Offset position, Size size) {
    final normalizedX = position.dx / size.width;
    final scaledX = ((normalizedX - 0.5) / 1.12 + 0.5) * 280;
    final scaledY = position.dy * 360 / size.height;

    if (scaledY >= 57 && scaledY <= 86 && scaledX >= 78 && scaledX <= 202) {
      return ZyclBrightnessChannel.dashboard;
    }
    if (scaledY >= 91 &&
        scaledY <= 285 &&
        (scaledX >= 53 && scaledX <= 75 || scaledX >= 205 && scaledX <= 227)) {
      return ZyclBrightnessChannel.doors;
    }
    if (scaledY >= 151 &&
        scaledY <= 194 &&
        (scaledX >= 78 && scaledX <= 123 || scaledX >= 157 && scaledX <= 202)) {
      return ZyclBrightnessChannel.feet;
    }
    if (scaledY >= 267 &&
        scaledY <= 302 &&
        (scaledX >= 78 && scaledX <= 123 || scaledX >= 157 && scaledX <= 202)) {
      return ZyclBrightnessChannel.feet;
    }
    return null;
  }
}

class _InteriorPainter extends CustomPainter {
  const _InteriorPainter(this.color, this.selectedChannel);

  final Color color;
  final ZyclBrightnessChannel? selectedChannel;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, 0);
    canvas.scale(size.width / 280 * 1.12, size.height / 360);
    canvas.translate(-140, 0);

    final body = Path()
      ..moveTo(104, 10)
      ..quadraticBezierTo(140, -2, 176, 10)
      ..lineTo(205, 34)
      ..quadraticBezierTo(225, 49, 229, 75)
      ..lineTo(236, 286)
      ..quadraticBezierTo(238, 321, 211, 342)
      ..quadraticBezierTo(140, 365, 69, 342)
      ..quadraticBezierTo(42, 321, 44, 286)
      ..lineTo(51, 75)
      ..quadraticBezierTo(55, 49, 75, 34)
      ..close();
    canvas.drawShadow(body, Colors.black.withOpacity(0.65), 14, true);
    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0xff191a1d)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = AmbientCarTheme.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final doorTrim = Paint()
      ..color = const Color(0xff35363a)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(58, 102), const Offset(55, 273), doorTrim);
    canvas.drawLine(const Offset(222, 102), const Offset(225, 273), doorTrim);

    final glassPaint = Paint()..color = const Color(0xff24262a);
    final glassBorder = Paint()
      ..color = const Color(0xff393b40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final windshield = RRect.fromRectAndRadius(
      const Rect.fromLTRB(83, 39, 197, 70),
      const Radius.circular(15),
    );
    canvas.drawRRect(windshield, glassPaint);
    canvas.drawRRect(windshield, glassBorder);

    final window = RRect.fromRectAndRadius(
      const Rect.fromLTRB(83, 302, 197, 330),
      const Radius.circular(12),
    );
    canvas.drawRRect(window, glassPaint);
    canvas.drawRRect(window, glassBorder);

    _drawSeat(canvas, const Rect.fromLTRB(78, 94, 128, 150));
    _drawSeat(canvas, const Rect.fromLTRB(152, 94, 202, 150));
    _drawSeat(canvas, const Rect.fromLTRB(78, 209, 128, 265));
    _drawSeat(canvas, const Rect.fromLTRB(152, 209, 202, 265));

    final console = RRect.fromRectAndRadius(
      const Rect.fromLTRB(132, 99, 148, 210),
      const Radius.circular(7),
    );
    canvas.drawRRect(console, Paint()..color = const Color(0xff111214));
    canvas.drawRRect(
      console,
      Paint()
        ..color = const Color(0xff35363a)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final dashboard = RRect.fromRectAndRadius(
      const Rect.fromLTRB(78, 57, 202, 85),
      const Radius.circular(8),
    );
    _drawLight(
      canvas,
      dashboard,
      ZyclBrightnessChannel.dashboard,
      height: 7,
    );
    for (final rect in [
      const Rect.fromLTRB(54, 100, 74, 278),
      const Rect.fromLTRB(206, 100, 226, 278),
    ]) {
      _drawLight(
        canvas,
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        ZyclBrightnessChannel.doors,
        height: 7,
        vertical: true,
      );
    }
    for (final rect in [
      const Rect.fromLTRB(80, 153, 121, 190),
      const Rect.fromLTRB(159, 153, 200, 190),
      const Rect.fromLTRB(80, 269, 121, 299),
      const Rect.fromLTRB(159, 269, 200, 299),
    ]) {
      _drawLight(
        canvas,
        RRect.fromRectAndRadius(rect, const Radius.circular(7)),
        ZyclBrightnessChannel.feet,
        height: 6,
      );
    }

    canvas.restore();
  }

  void _drawSeat(Canvas canvas, Rect rect) {
    final seat = RRect.fromRectAndRadius(rect, const Radius.circular(15));
    canvas.drawRRect(seat, Paint()..color = const Color(0xff2a2b2f));
    canvas.drawRRect(
      seat,
      Paint()
        ..color = const Color(0xff48494e)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final backrest = Rect.fromLTWH(
      rect.left + 5,
      rect.top + 6,
      rect.width - 10,
      rect.height * 0.56,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(backrest, const Radius.circular(10)),
      Paint()..color = const Color(0xff202124),
    );
  }

  void _drawLight(
    Canvas canvas,
    RRect rect,
    ZyclBrightnessChannel channel, {
    required double height,
    bool vertical = false,
  }) {
    final selected = selectedChannel == channel;
    final fullCabinPreview = selectedChannel == null;
    final opacity = fullCabinPreview
        ? 0.8
        : selected
            ? 1.0
            : 0.28;
    final lightRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: rect.center,
        width: vertical ? math.min(height, rect.width) : rect.width,
        height: vertical ? rect.height : math.min(height, rect.height),
      ),
      Radius.circular(height / 2),
    );
    if (selected) {
      canvas.drawRRect(
        rect,
        Paint()
          ..color = color.withOpacity(0.13)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = color.withOpacity(0.1),
      );
    }
    canvas.drawRRect(
      lightRect,
      Paint()
        ..color = color.withOpacity(opacity * 0.34)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(lightRect, Paint()..color = color.withOpacity(opacity));
    if (selected) {
      canvas.drawRRect(
        rect,
        Paint()
          ..color = AmbientCarTheme.lightGold.withOpacity(0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
  }

  @override
  bool shouldRepaint(_InteriorPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.selectedChannel != selectedChannel;
}
