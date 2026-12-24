import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Modern hero readiness card with an animated radial progress arc,
/// semantic tier badge, quick stats, and an optional 5-step progress bar.
class ReadinessRingCard extends StatelessWidget {
  const ReadinessRingCard({
    super.key,
    required this.score,
    required this.subtitle,
    this.completedLabel,
    this.profileStatusLabel,
    this.completedSegments,
    this.totalSegments = 5,
    this.onActionTap,
    this.actionLabel,
  });

  final double score;
  final String subtitle;
  final String? completedLabel;
  final String? profileStatusLabel;
  final int? completedSegments;
  final int totalSegments;
  final VoidCallback? onActionTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final clamped = score.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();

    final Color accentColor;
    final String tierLabel;
    final IconData tierIcon;
    if (clamped >= 0.8) {
      accentColor = const Color(0xFF4ADE80);
      tierLabel = 'Strong readiness';
      tierIcon = Icons.verified_rounded;
    } else if (clamped >= 0.4) {
      accentColor = const Color(0xFFFBBF24);
      tierLabel = 'Building readiness';
      tierIcon = Icons.trending_up_rounded;
    } else {
      accentColor = const Color(0xFF5EEAD4);
      tierLabel = 'Getting started';
      tierIcon = Icons.shield_outlined;
    }

    final gradientColors = isDark
        ? const <Color>[
            Color(0xFF0D2F32),
            Color(0xFF134E4A),
            Color(0xFF0F172A),
          ]
        : const <Color>[
            AppTheme.seedPrimary,
            Color(0xFF115E59),
            Color(0xFF134E4A),
          ];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(24),
        border: isDark
            ? Border.all(color: const Color(0xFF2DD4BF).withAlpha(55))
            : null,
        boxShadow: isDark
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: AppTheme.seedPrimary.withAlpha(62),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -42,
              right: -36,
              child: IgnorePointer(
                child: Container(
                  width: 156,
                  height: 156,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(isDark ? 12 : 20),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -56,
              left: 48,
              child: IgnorePointer(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withAlpha(24),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      _AnimatedRadialGauge(
                        value: clamped,
                        percent: percent,
                        arcColor: accentColor,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(26),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withAlpha(38),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(tierIcon, size: 14, color: accentColor),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      tierLabel,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.2,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Evacuation Readiness',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withAlpha(218),
                                    height: 1.35,
                                  ),
                            ),
                            if (completedLabel != null ||
                                profileStatusLabel != null) ...<Widget>[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: <Widget>[
                                  if (profileStatusLabel != null)
                                    _HeroStatChip(
                                      icon: Icons.badge_outlined,
                                      label: profileStatusLabel!,
                                    ),
                                  if (completedLabel != null)
                                    _HeroStatChip(
                                      icon: Icons.history_edu_outlined,
                                      label: completedLabel!,
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (completedSegments != null && totalSegments > 0) ...<Widget>[
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: List<Widget>.generate(
                              totalSegments,
                              (index) {
                                final filled = index < completedSegments!;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: index == totalSegments - 1 ? 0 : 6,
                                    ),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 280),
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: filled
                                            ? accentColor
                                            : Colors.white.withAlpha(46),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        if (onActionTap != null && actionLabel != null) ...<Widget>[
                          const SizedBox(width: 14),
                          Material(
                            color: Colors.white.withAlpha(30),
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: onActionTap,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      actionLabel!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedRadialGauge extends StatelessWidget {
  const _AnimatedRadialGauge({
    required this.value,
    required this.percent,
    required this.arcColor,
  });

  final double value;
  final int percent;
  final Color arcColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          return CustomPaint(
            painter: _RadialArcPainter(
              progress: animatedValue,
              trackColor: Colors.white.withAlpha(42),
              progressColor: arcColor,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$percent%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'READY',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white.withAlpha(190),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RadialArcPainter extends CustomPainter {
  const _RadialArcPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 9.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(rect, -math.pi / 2, sweep, false, progressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadialArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(24),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: Colors.white.withAlpha(220)),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
