import 'dart:math';
import 'package:flutter/material.dart';
import '../core/constants/safety_constants.dart';
import '../models/evacuation_route.dart';
import '../models/floor_plan.dart';
import '../models/safety_marker.dart';
import 'local_image.dart';

class FloorMapCanvas extends StatelessWidget {
  final FloorPlan floor;
  final void Function(double x, double y)? onTapCanvas;
  final void Function(SafetyMarker marker)? onTapMarker;
  final void Function(FloorZone zone)? onTapZone;
  final bool showRoutes;
  final bool showLegend;

  const FloorMapCanvas({
    super.key,
    required this.floor,
    this.onTapCanvas,
    this.onTapMarker,
    this.onTapZone,
    this.showRoutes = true,
    this.showLegend = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: floor.width / floor.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF14202E) : Colors.white,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.borderGrey,
                  width: 1.4,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final sx = constraints.maxWidth / floor.width;
                  final sy = constraints.maxHeight / floor.height;
                  return InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 3.5,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (details) {
                        final lx = (details.localPosition.dx / sx).clamp(0.0, floor.width);
                        final ly = (details.localPosition.dy / sy).clamp(0.0, floor.height);

                        // Check marker hit first
                        if (onTapMarker != null) {
                          for (final m in floor.markers.reversed) {
                            final dx = (m.x - lx) * sx;
                            final dy = (m.y - ly) * sy;
                            if (sqrt(dx * dx + dy * dy) <= 18) {
                              onTapMarker!(m);
                              return;
                            }
                          }
                        }

                        // Check zone hit if no canvas placement override
                        if (onTapCanvas != null) {
                          onTapCanvas!(lx, ly);
                          return;
                        }

                        if (onTapZone != null) {
                          for (final z in floor.zones.reversed) {
                            if (z.contains(lx, ly)) {
                              onTapZone!(z);
                              return;
                            }
                          }
                        }
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (floor.imagePath != null && floor.imagePath!.isNotEmpty)
                            Opacity(
                              opacity: 0.42,
                              child: buildLocalImageWidget(floor.imagePath!),
                            ),
                          CustomPaint(
                            painter: _FloorPlanPainter(
                              floor: floor,
                              showRoutes: showRoutes,
                              isDark: isDark,
                            ),
                          ),
                          ...floor.markers.map((m) {
                            final px = m.x * sx;
                            final py = m.y * sy;
                            final badgeColor = m.blocked ? Colors.grey.shade700 : m.type.color;
                            return Positioned(
                              left: px - 14,
                              top: py - 14,
                              child: GestureDetector(
                                onTap: onTapMarker != null ? () => onTapMarker!(m) : null,
                                child: Tooltip(
                                  message: '${m.label} (${m.type.label})',
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: badgeColor,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x33000000),
                                              blurRadius: 4,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          m.blocked ? Icons.block_rounded : m.type.icon,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.only(top: 1),
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.85),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          m.label,
                                          style: TextStyle(
                                            fontSize: 7.5,
                                            fontWeight: FontWeight.w700,
                                            color: isDark ? Colors.white : const Color(0xFF1A2533),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        if (showLegend) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: const [
              _LegendDot(color: AppColors.primaryBlue, label: 'Primary Route'),
              _LegendDot(color: AppColors.warningAmber, label: 'Alt Route'),
              _LegendDot(color: AppColors.safeGreen, label: 'Exit'),
              _LegendDot(color: AppColors.emergencyRed, label: 'Extinguisher / Restricted'),
              _LegendDot(color: AppColors.tealAccessible, label: 'Accessible / Assembly'),
              _LegendDot(color: AppColors.purpleStairs, label: 'Staircase'),
            ],
          ),
        ],
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.5),
        ),
      ],
    );
  }
}

class _FloorPlanPainter extends CustomPainter {
  final FloorPlan floor;
  final bool showRoutes;
  final bool isDark;

  _FloorPlanPainter({
    required this.floor,
    required this.showRoutes,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / floor.width;
    final sy = size.height / floor.height;

    // Subtle blueprint grid
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : AppColors.primaryBlue).withValues(alpha: 0.06)
      ..strokeWidth = 0.8;
    for (double x = 0; x <= floor.width; x += 50) {
      canvas.drawLine(Offset(x * sx, 0), Offset(x * sx, size.height), gridPaint);
    }
    for (double y = 0; y <= floor.height; y += 50) {
      canvas.drawLine(Offset(0, y * sy), Offset(size.width, y * sy), gridPaint);
    }

    // Draw zones (corridors first, rooms, accessible paths, restricted on top)
    final sortedZones = [...floor.zones]
      ..sort((a, b) => _zoneLayer(a.type).compareTo(_zoneLayer(b.type)));

    for (final z in sortedZones) {
      final rect = Rect.fromLTWH(z.x * sx, z.y * sy, z.width * sx, z.height * sy);
      final fill = _zoneFill(z.type, isDark);
      final border = _zoneBorder(z.type, isDark);

      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas.drawRRect(rrect, Paint()..color = fill);
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = z.type.isRestricted ? 1.8 : 1.1,
      );

      // Diagonal hatching for restricted zones
      if (z.type.isRestricted) {
        canvas.save();
        canvas.clipRRect(rrect);
        final hatchPaint = Paint()
          ..color = AppColors.emergencyRed.withValues(alpha: 0.25)
          ..strokeWidth = 1.2;
        for (double d = -rect.height; d < rect.width + rect.height; d += 12) {
          canvas.drawLine(
            Offset(rect.left + d, rect.top),
            Offset(rect.left + d - rect.height, rect.bottom),
            hatchPaint,
          );
        }
        canvas.restore();
      }

      // Zone label
      final tp = TextPainter(
        text: TextSpan(
          text: z.type.isRestricted ? '${z.label}\n(${z.type.label})' : z.label,
          style: TextStyle(
            fontSize: 9.2,
            fontWeight: FontWeight.w700,
            color: z.type.isRestricted
                ? (isDark ? const Color(0xFFFFCDD2) : AppColors.emergencyRedDark)
                : (isDark ? const Color(0xFFD5E3F2) : const Color(0xFF233447)),
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: max(20, rect.width - 8));
      tp.paint(
        canvas,
        Offset(
          rect.center.dx - tp.width / 2,
          rect.center.dy - tp.height / 2,
        ),
      );
    }

    // Routes & directional arrows
    if (showRoutes) {
      for (final route in floor.routes.reversed) {
        _drawRoute(canvas, route, sx, sy);
      }
    }
  }

  void _drawRoute(Canvas canvas, EvacuationRoute route, double sx, double sy) {
    if (route.waypoints.length < 2) return;
    final color = route.isPrimary ? AppColors.primaryBlue : AppColors.warningAmber;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = route.isPrimary ? 3.4 : 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(route.waypoints.first.x * sx, route.waypoints.first.y * sy);
    for (final pt in route.waypoints.skip(1)) {
      path.lineTo(pt.x * sx, pt.y * sy);
    }

    if (route.isPrimary) {
      canvas.drawPath(path, paint);
    } else {
      // Dashed secondary route
      for (final metric in path.computeMetrics()) {
        double dist = 0;
        while (dist < metric.length) {
          final next = min(dist + 8, metric.length);
          canvas.drawPath(metric.extractPath(dist, next), paint);
          dist += 14;
        }
      }
    }

    // Draw directional arrowheads along segments
    final arrowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (final metric in path.computeMetrics()) {
      const step = 42.0;
      for (double d = 24; d < metric.length - 8; d += step) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent == null) continue;
        final pos = tangent.position;
        final angle = tangent.angle;
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle);
        final arrow = Path()
          ..moveTo(6, 0)
          ..lineTo(-5, -4.5)
          ..lineTo(-3, 0)
          ..lineTo(-5, 4.5)
          ..close();
        canvas.drawPath(arrow, arrowPaint);
        canvas.restore();
      }
    }
  }

  int _zoneLayer(ZoneType type) {
    switch (type) {
      case ZoneType.corridor:
        return 0;
      case ZoneType.accessiblePath:
        return 1;
      case ZoneType.room:
        return 2;
      case ZoneType.blocked:
      case ZoneType.locked:
      case ZoneType.unsafe:
        return 3;
    }
  }

  Color _zoneFill(ZoneType type, bool dark) {
    switch (type) {
      case ZoneType.corridor:
        return dark ? const Color(0xFF213042) : const Color(0xFFECEFF1);
      case ZoneType.accessiblePath:
        return dark ? const Color(0xFF163834) : const Color(0xFFE0F2F1);
      case ZoneType.room:
        return dark ? const Color(0xFF1B2B40) : const Color(0xFFE3F2FD);
      case ZoneType.blocked:
      case ZoneType.locked:
      case ZoneType.unsafe:
        return dark ? const Color(0xFF3E1D21) : const Color(0xFFFFEBEE);
    }
  }

  Color _zoneBorder(ZoneType type, bool dark) {
    switch (type) {
      case ZoneType.corridor:
        return dark ? const Color(0xFF3F5368) : const Color(0xFFB0BEC5);
      case ZoneType.accessiblePath:
        return AppColors.tealAccessible.withValues(alpha: 0.7);
      case ZoneType.room:
        return dark ? const Color(0xFF3F6A9A) : const Color(0xFF90CAF9);
      case ZoneType.blocked:
      case ZoneType.locked:
      case ZoneType.unsafe:
        return AppColors.emergencyRed;
    }
  }

  @override
  bool shouldRepaint(covariant _FloorPlanPainter oldDelegate) =>
      oldDelegate.floor != floor ||
      oldDelegate.showRoutes != showRoutes ||
      oldDelegate.isDark != isDark;
}
