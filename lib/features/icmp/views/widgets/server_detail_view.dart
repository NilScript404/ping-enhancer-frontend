import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/icmp/models/ping_target.dart';
import 'server_result_card.dart';

class ServerDetailView extends StatefulWidget {
  const ServerDetailView({
    super.key,
    required this.target,
    required this.isSelected,
    required this.isTesting,
    required this.onBack,
    required this.onRetest,
    required this.onToggleSelect,
  });

  final PingTarget target;
  final bool isSelected;
  final bool isTesting;
  final VoidCallback onBack;
  final VoidCallback onRetest;
  final VoidCallback onToggleSelect;

  @override
  State<ServerDetailView> createState() => _ServerDetailViewState();
}

class _ServerDetailViewState extends State<ServerDetailView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isTesting) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ServerDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isTesting && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (!widget.isTesting && _spinController.isAnimating) {
      _spinController.stop();
      _spinController.reset();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  List<int?> _buildProbes(PingTarget target) {
    const totalProbes = 10;
    final lostCount = ((target.loss.clamp(0, 100)) / 10).round();
    final receivedCount = (totalProbes - lostCount).clamp(0, totalProbes);

    if (target.min == 0 && target.avg == 0 && target.max == 0 && target.loss == 0) {
      return List<int?>.filled(totalProbes, 0);
    }

    final probes = <int?>[];
    final minVal = target.min;
    final maxVal = target.max >= minVal ? target.max : minVal;
    final avgVal = target.avg.clamp(minVal, maxVal);
    final offsets = [0.0, 0.85, 0.5, 0.15, 1.0, 0.65, 0.35, 0.0, 0.8, 0.5];

    for (var i = 0; i < totalProbes; i++) {
      if (i >= receivedCount) {
        probes.add(null);
      } else if (minVal == maxVal) {
        probes.add(avgVal);
      } else {
        final v = (minVal + (maxVal - minVal) * offsets[i]).round();
        probes.add(v.clamp(minVal, maxVal));
      }
    }
    return probes;
  }

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final target = widget.target;
    final unselectedRing =
    isDark ? const Color(0xFF45556C) : const Color(0xFF90A1B9);

    final probes = _buildProbes(target);
    final hasData =
    !(target.min == 0 && target.avg == 0 && target.max == 0 && target.loss == 0);
    final receivedCount = hasData
        ? probes.where((ms) => ms != null).length
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Detail Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: p.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Action Row: All Servers | Retest / Testing… + Select circle
              SizedBox(
                height: 28,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: widget.onBack,
                      child: Container(
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: p.buttonSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_rounded,
                              size: 14,
                              color: p.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'All Servers',
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Retest / Testing… pill (opacity 0.66 while testing)
                        GestureDetector(
                          onTap: widget.isTesting ? null : widget.onRetest,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 160),
                            opacity: widget.isTesting ? 0.66 : 1.0,
                            child: Container(
                              height: 28,
                              padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: p.accent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedBuilder(
                                    animation: _spinController,
                                    builder: (_, child) => Transform.rotate(
                                      angle:
                                      _spinController.value * 2 * math.pi,
                                      child: child,
                                    ),
                                    child: Icon(
                                      Icons.refresh_rounded,
                                      size: 13,
                                      color: p.onAccent,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.isTesting ? 'Testing…' : 'Retest',
                                    style: TextStyle(
                                      color: p.onAccent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Select this server circle (23 x 23)
                        GestureDetector(
                          onTap: widget.onToggleSelect,
                          child: Container(
                            width: 23,
                            height: 23,
                            decoration: BoxDecoration(
                              color: widget.isSelected
                                  ? p.accent
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: widget.isSelected
                                    ? p.accent
                                    : unselectedRing,
                                width: 1,
                              ),
                            ),
                            child: widget.isSelected
                                ? Icon(
                              Icons.check,
                              size: 12,
                              color: p.onAccent,
                            )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Server Identity Row
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.scaffoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.border),
                    ),
                    child: Text(
                      target.countryCode,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          target.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            height: 18 / 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${target.type} · 10 ICMP Echo Probes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                            target.isRelay ? p.accent : p.secondaryAccent,
                            fontSize: 11,
                            height: 14 / 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // 4 Metric Pills
              SizedBox(
                height: 46,
                child: Row(
                  children: [
                    Expanded(
                      child: ResultMetric(
                        label: 'Min',
                        value: '${target.min} ms',
                        valueColor: p.accent,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ResultMetric(
                        label: 'Avg',
                        value: '${target.avg} ms',
                        valueColor: p.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ResultMetric(
                        label: 'Max',
                        value: '${target.max} ms',
                        valueColor: p.warning,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ResultMetric(
                        label: 'Loss',
                        value: '${target.loss}%',
                        valueColor: target.loss == 0 ? p.accent : p.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Attempted ICMP Pings Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: p.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Attempted ICMP Pings',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      widget.isTesting
                          ? 'Testing…'
                          : '$receivedCount/10 received',
                      style: TextStyle(
                        color: p.textSubtle,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < probes.length; i++)
                SizedBox(
                  height: 30,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 33,
                        child: Text(
                          '#${i + 1}',
                          style: TextStyle(
                            color: p.textSubtle,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.isTesting
                              ? '64B · Sending echo…'
                              : (!hasData
                              ? '64B · Not tested yet'
                              : (probes[i] != null
                              ? '64B · TTL 58'
                              : 'Request timed out')),
                          style: TextStyle(
                            color: (!widget.isTesting &&
                                hasData &&
                                probes[i] == null)
                                ? p.danger
                                : p.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        widget.isTesting
                            ? '…'
                            : (!hasData
                            ? '--'
                            : (probes[i] != null
                            ? '${probes[i]} ms'
                            : 'Timeout')),
                        style: TextStyle(
                          color: (!widget.isTesting &&
                              hasData &&
                              probes[i] == null)
                              ? p.danger
                              : p.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}