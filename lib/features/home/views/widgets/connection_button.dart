import 'dart:math' as math;
import 'package:flutter/material.dart';

enum ConnectionVisualState { idle, connecting, connected }

class FigmaConnectionButton extends StatefulWidget {
  final ConnectionVisualState state;
  final String elapsedTime;
  final VoidCallback? onTap;

  const FigmaConnectionButton({
    super.key,
    required this.state,
    this.elapsedTime = '00:00:00',
    this.onTap,
  });

  @override
  State<FigmaConnectionButton> createState() => _FigmaConnectionButtonState();
}

class _FigmaConnectionButtonState extends State<FigmaConnectionButton>
    with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _pulseController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant FigmaConnectionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    switch (widget.state) {
      case ConnectionVisualState.idle:
        _spinController.stop();
        _pulseController.stop();
        _pulseController.value = 0;
        break;
      case ConnectionVisualState.connecting:
        _spinController.duration = const Duration(seconds: 3);
        _spinController.repeat();
        _pulseController.duration = const Duration(milliseconds: 900);
        _pulseController.repeat(reverse: true);
        break;
      case ConnectionVisualState.connected:
        _spinController.duration = const Duration(seconds: 14);
        _spinController.repeat();
        _pulseController.duration = const Duration(milliseconds: 2200);
        _pulseController.repeat(reverse: true);
        break;
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = _resolveColors(widget.state, isDark);
    final statusLabel = switch (widget.state) {
      ConnectionVisualState.idle => 'Connect',
      ConnectionVisualState.connecting => 'Connecting',
      ConnectionVisualState.connected => 'Connected',
    };

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: SizedBox(
          width: 146,
          height: 146,
          child: AnimatedBuilder(
            animation: Listenable.merge([_spinController, _pulseController]),
            builder: (context, child) {
              final pulse = CurvedAnimation(
                parent: _pulseController,
                curve: Curves.easeInOut,
              ).value;

              final innerInset = switch (widget.state) {
                ConnectionVisualState.idle => 7.0,
                ConnectionVisualState.connecting => 7.0 - (pulse * 4.0),
                ConnectionVisualState.connected => 7.0 - (pulse * 2.0),
              };

              final innerOpacity = switch (widget.state) {
                ConnectionVisualState.idle => colors.innerRingOpacity,
                ConnectionVisualState.connecting =>
                    (colors.innerRingOpacity * (0.6 + 0.4 * pulse))
                        .clamp(0.0, 1.0),
                ConnectionVisualState.connected =>
                    (colors.innerRingOpacity * (0.75 + 0.25 * pulse))
                        .clamp(0.0, 1.0),
              };

              final glowSpread = widget.state == ConnectionVisualState.connected
                  ? 4.0 + (pulse * 6.0)
                  : (widget.state == ConnectionVisualState.connecting
                  ? 2.0 + (pulse * 4.0)
                  : 0.0);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Rotating outer dashed ring
                  Positioned.fill(
                    child: Transform.rotate(
                      angle: _spinController.value * 2 * math.pi,
                      child: Opacity(
                        opacity: colors.outerRingOpacity,
                        child: CustomPaint(
                          painter: _DashedCirclePainter(
                            color: colors.outerRing,
                            strokeWidth: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Pulsing inner ring
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(innerInset),
                      child: Opacity(
                        opacity: innerOpacity,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.innerRing,
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Button face (118 x 118)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    width: 118,
                    height: 118,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.faceBg,
                      border: Border.all(color: colors.faceBorder, width: 2),
                      boxShadow: colors.glowColor != null
                          ? [
                        BoxShadow(
                          color: colors.glowColor!,
                          blurRadius: 28,
                          spreadRadius: glowSpread,
                        ),
                      ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.power_settings_new_rounded,
                          size: 26,
                          color: colors.icon,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            color: colors.statusText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                            height: 16 / 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.elapsedTime,
                          style: TextStyle(
                            color: colors.timerText,
                            fontSize: 10,
                            fontFamily: 'monospace',
                            height: 13 / 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  _BtnColors _resolveColors(ConnectionVisualState state, bool isDark) {
    if (isDark) {
      return switch (state) {
        ConnectionVisualState.idle => const _BtnColors(
          faceBg: Color(0xFF1A202F),
          faceBorder: Color(0xFF3A4657),
          icon: Color(0xFFABB6C5),
          statusText: Color(0xFFBAC4D3),
          timerText: Color(0xFF9BA7B9),
          outerRing: Color(0xFF1B2131),
          outerRingOpacity: 1.0,
          innerRing: Color(0xFF242F40),
          innerRingOpacity: 0.5,
        ),
        ConnectionVisualState.connecting => const _BtnColors(
          faceBg: Color(0xFF1B2D3C),
          faceBorder: Color(0xFF3F6478),
          icon: Color(0xFF48B8E8),
          statusText: Color(0xFFA7CADC),
          timerText: Color(0xFF98ADBF),
          outerRing: Color(0xFF284458),
          outerRingOpacity: 0.42,
          innerRing: Color(0xFF35586D),
          innerRingOpacity: 0.58,
          glowColor: Color(0x2248B8E8),
        ),
        ConnectionVisualState.connected => const _BtnColors(
          faceBg: Color(0xFF153B55),
          faceBorder: Color(0xFF37BCF7),
          icon: Color(0xFF45BCEC),
          statusText: Color(0xFF55BFF1),
          timerText: Color(0xFF9FB9CB),
          outerRing: Color(0xFF2B6680),
          outerRingOpacity: 0.52,
          innerRing: Color(0xFF254E68),
          innerRingOpacity: 0.65,
          glowColor: Color(0x3337BCF7),
        ),
      };
    }

    return switch (state) {
      ConnectionVisualState.idle => const _BtnColors(
        faceBg: Color(0xFFEEF1F6),
        faceBorder: Color(0xFF90A1B9),
        icon: Color(0xFF1D293D),
        statusText: Color(0xFF1D293D),
        timerText: Color(0xFF45556C),
        outerRing: Color(0xFFE2E8F0),
        outerRingOpacity: 1.0,
        innerRing: Color(0xFFE2E8F0),
        innerRingOpacity: 0.5,
      ),
      ConnectionVisualState.connecting => const _BtnColors(
        faceBg: Color(0xFFE9EFFF),
        faceBorder: Color(0xFF536FE1),
        icon: Color(0xFF2342A5),
        statusText: Color(0xFF2342A5),
        timerText: Color(0xFF3C54A0),
        outerRing: Color(0xFF536FE1),
        outerRingOpacity: 0.42,
        innerRing: Color(0xFF536FE1),
        innerRingOpacity: 0.58,
        glowColor: Color(0x26536FE1),
      ),
      ConnectionVisualState.connected => const _BtnColors(
        faceBg: Color(0xFFCDE6F4),
        faceBorder: Color(0xFF147DAA),
        icon: Color(0xFF126794),
        statusText: Color(0xFF17658B),
        timerText: Color(0xFF435665),
        outerRing: Color(0xFF83B5CE),
        outerRingOpacity: 0.52,
        innerRing: Color(0xFFC8E1EE),
        innerRingOpacity: 0.65,
        glowColor: Color(0x3B58ABD4),
      ),
    };
  }
}

class _BtnColors {
  final Color faceBg;
  final Color faceBorder;
  final Color icon;
  final Color statusText;
  final Color timerText;
  final Color outerRing;
  final double outerRingOpacity;
  final Color innerRing;
  final double innerRingOpacity;
  final Color? glowColor;

  const _BtnColors({
    required this.faceBg,
    required this.faceBorder,
    required this.icon,
    required this.statusText,
    required this.timerText,
    required this.outerRing,
    required this.outerRingOpacity,
    required this.innerRing,
    required this.innerRingOpacity,
    this.glowColor,
  });
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    const dashCount = 48;
    const sweep = (2 * math.pi) / dashCount;
    const dashSweep = sweep * 0.5;

    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        dashSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}