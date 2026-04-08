import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:eta/utils/constants.dart';

class GaugeWidget extends StatefulWidget {
  final double value;
  final double maxValue;
  final String label;
  final String unit;
  final bool isAlert;

  const GaugeWidget({
    super.key,
    required this.value,
    required this.maxValue,
    required this.label,
    required this.unit,
    this.isAlert = false,
  });

  @override
  State<GaugeWidget> createState() => _GaugeWidgetState();
}

class _GaugeWidgetState extends State<GaugeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppConstants.animDuration,
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: widget.value)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void didUpdateWidget(GaugeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = oldWidget.value;
      _animation = Tween<double>(begin: _previousValue, end: widget.value)
          .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: 220,
          height: 220,
          child: CustomPaint(
            painter: _GaugePainter(
              value: _animation.value,
              maxValue: widget.maxValue,
              isDark: isDark,
              isAlert: widget.isAlert,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _animation.value.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: widget.isAlert
                          ? AppColors.danger
                          : (isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.unit,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: widget.isAlert
                          ? AppColors.danger.withAlpha(180)
                          : (isDark ? Colors.white54 : Colors.black45),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white38 : Colors.black38,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final double maxValue;
  final bool isDark;
  final bool isAlert;

  _GaugePainter({
    required this.value,
    required this.maxValue,
    required this.isDark,
    required this.isAlert,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;
    const startAngle = 2.3; // ~132 degrees
    const sweepAngle = 4.6; // ~264 degrees (about 3/4 circle)
    final percentage = (value / maxValue).clamp(0.0, 1.0);

    // Draw background arc
    final bgPaint = Paint()
      ..color = isDark ? Colors.white.withAlpha(15) : Colors.black.withAlpha(15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Draw value arc with gradient
    if (percentage > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final gradient = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: isAlert
            ? [AppColors.danger, AppColors.danger]
            : AppColors.gaugeGradient,
      );

      final valuePaint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle * percentage,
        false,
        valuePaint,
      );

      // Draw glow effect at the end
      final endAngle = startAngle + sweepAngle * percentage;
      final glowX = center.dx + radius * math.cos(endAngle);
      final glowY = center.dy + radius * math.sin(endAngle);

      final glowPaint = Paint()
        ..color = (isAlert ? AppColors.danger : AppColors.primaryStart)
            .withAlpha(60)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

      canvas.drawCircle(Offset(glowX, glowY), 10, glowPaint);
    }

    // Draw tick marks
    for (int i = 0; i <= 10; i++) {
      final tickAngle = startAngle + (sweepAngle / 10) * i;
      final outerRadius = radius + 16;
      final innerRadius = radius + (i % 5 == 0 ? 10 : 13);

      final x1 = center.dx + outerRadius * math.cos(tickAngle);
      final y1 = center.dy + outerRadius * math.sin(tickAngle);
      final x2 = center.dx + innerRadius * math.cos(tickAngle);
      final y2 = center.dy + innerRadius * math.sin(tickAngle);

      final tickPaint = Paint()
        ..color = isDark ? Colors.white.withAlpha(40) : Colors.black.withAlpha(40)
        ..strokeWidth = i % 5 == 0 ? 2 : 1
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.isAlert != isAlert;
  }
}
