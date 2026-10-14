import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../foundation/agent_palette.dart';

const aircraftAsset = 'assets/images/aviation/plane-v2.png';
const headsetAsset = 'assets/images/aviation/headset-v2.png';
const luggageAsset = 'assets/images/aviation/luggage-v2.png';

/// A short aircraft sweep answers navigation; it never blocks pointer input.
class FlightTransition extends StatefulWidget {
  const FlightTransition({
    super.key,
    required this.pageKey,
    required this.child,
  });
  final Object pageKey;
  final Widget child;

  @override
  State<FlightTransition> createState() => _FlightTransitionState();
}

class _FlightTransitionState extends State<FlightTransition>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant FlightTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageKey != widget.pageKey) {
      if (MediaQuery.disableAnimationsOf(context)) {
        controller.value = 1;
      } else {
        controller.forward(from: 0);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.value = 1;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: widget.child,
    builder: (context, child) => LayoutBuilder(
      builder: (context, box) {
        final progress = Curves.easeOutCubic.transform(controller.value);
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final path = Path()
          ..moveTo(-80, 90)
          ..cubicTo(
            box.maxWidth * .25,
            10,
            box.maxWidth * .72,
            130,
            box.maxWidth + 80,
            35,
          );
        final metric = path.computeMetrics().first;
        final tangent = metric.getTangentForOffset(metric.length * progress)!;
        return Stack(
          children: [
            Opacity(
              opacity: .75 + .25 * progress,
              child: Transform.translate(
                offset: Offset(0, 5 * (1 - progress)),
                child: child,
              ),
            ),
            if (controller.isAnimating)
              Positioned.fill(
                child: IgnorePointer(
                  key: const ValueKey('plane-page-transition'),
                  child: ExcludeSemantics(
                    child: Transform.flip(
                      flipX: rtl,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _FlightTrail(
                                path,
                                progress,
                                context.agentPalette.primary,
                              ),
                            ),
                          ),
                          Positioned(
                            left: tangent.position.dx - 48,
                            top: tangent.position.dy - 32,
                            child: Transform.rotate(
                              angle: tangent.angle + math.pi / 5,
                              child: Image.asset(
                                aircraftAsset,
                                width: 96,
                                height: 64,
                                cacheWidth: 240,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _FlightTrail extends CustomPainter {
  _FlightTrail(this.path, this.progress, this.color);
  final Path path;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final metric = path.computeMetrics().first;
    final trail = metric.extractPath(
      math.max(0, metric.length * (progress - .16)),
      metric.length * progress,
    );
    canvas.drawPath(
      trail,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: .3),
    );
  }

  @override
  bool shouldRepaint(covariant _FlightTrail old) =>
      old.progress != progress || old.color != color;
}

/// The hero aircraft takes off once and can be replayed on demand.
class TakeoffAircraft extends StatefulWidget {
  const TakeoffAircraft({super.key, required this.replayLabel});
  final String replayLabel;

  @override
  State<TakeoffAircraft> createState() => _TakeoffAircraftState();
}

class _TakeoffAircraftState extends State<TakeoffAircraft>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.value = 1;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: ExcludeSemantics(
          child: Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              painter: _HeroRoute(context.agentPalette.primary),
            ),
          ),
        ),
      ),
      Positioned.fill(
        child: AnimatedBuilder(
          animation: controller,
          child: Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: Image.asset(
              aircraftAsset,
              fit: BoxFit.contain,
              cacheWidth: 920,
              excludeFromSemantics: true,
            ),
          ),
          builder: (context, child) {
            final progress = Curves.easeOutCubic.transform(controller.value);
            return Opacity(
              opacity: progress.clamp(0, 1),
              child: Transform.translate(
                offset: Offset(
                  (Directionality.of(context) == TextDirection.rtl ? -65 : 65) *
                      (1 - progress),
                  35 * (1 - progress) - math.sin(progress * math.pi) * 10,
                ),
                child: Transform.rotate(
                  angle: -.035 * math.sin(progress * math.pi),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
      PositionedDirectional(
        end: 2,
        bottom: 2,
        child: IconButton(
          key: const ValueKey('replay-takeoff'),
          tooltip: widget.replayLabel,
          onPressed: MediaQuery.disableAnimationsOf(context)
              ? null
              : () => controller.forward(from: 0),
          icon: const Icon(Icons.replay_rounded, size: 18),
        ),
      ),
    ],
  );
}

class _HeroRoute extends CustomPainter {
  _HeroRoute(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .5, size.height * .58);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * .85,
        height: size.height * .83,
      ),
      Paint()..color = color.withValues(alpha: .07),
    );
    final path = Path()
      ..moveTo(5, size.height * .88)
      ..cubicTo(
        size.width * .35,
        size.height * 1.1,
        size.width * .46,
        size.height * .07,
        size.width * .97,
        size.height * .2,
      );
    final metric = path.computeMetrics().first;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color.withValues(alpha: .24);
    for (double offset = 0; offset < metric.length; offset += 12) {
      canvas.drawPath(
        metric.extractPath(offset, math.min(offset + 5, metric.length)),
        paint,
      );
    }
    for (final point in [
      Offset(5, size.height * .88),
      Offset(size.width * .97, size.height * .2),
    ]) {
      canvas.drawCircle(
        point,
        4,
        Paint()..color = color.withValues(alpha: .65),
      );
      canvas.drawCircle(
        point,
        8,
        Paint()..color = color.withValues(alpha: .08),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroRoute old) => old.color != color;
}
