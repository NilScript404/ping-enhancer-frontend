import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/icmp/models/ping_target.dart';

class ServerResultCard extends StatelessWidget {
  const ServerResultCard({
    super.key,
    required this.target,
    this.isSelected = false,
    this.onDetailsTap,
    this.onSelectTap,
  });

  final PingTarget target;
  final bool isSelected;
  final VoidCallback? onDetailsTap;
  final VoidCallback? onSelectTap;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final relay = target.isRelay;

    final badgeTextColor = isSelected
        ? (isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1))
        : p.textSecondary;
    final unselectedRing =
    isDark ? const Color(0xFF45556C) : const Color(0xFF90A1B9);

    final cardBg = isSelected ? const Color(0x1A38BDF8) : p.innerCardBg;
    final cardBorder = isSelected ? const Color(0x6638BDF8) : p.border;

    return GestureDetector(
      onTap: onSelectTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          border: Border.all(color: cardBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 36,
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0x3338BDF8)
                          : p.scaffoldBg,
                      border: Border.all(
                        color: isSelected ? p.accentBorder : p.border,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      target.countryCode,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w700,
                        color: badgeTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          target.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          target.type,
                          style: TextStyle(
                            fontSize: 10,
                            height: 13 / 10,
                            fontWeight: FontWeight.w500,
                            color: relay ? p.accent : p.secondaryAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Ping details circular button (30 x 30) — opens server test/details
                  GestureDetector(
                    onTap: onDetailsTap,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: p.buttonSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.show_chart_rounded,
                        size: 15,
                        color: p.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Select circle (20 x 20)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: isSelected ? p.accent : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? p.accent : unselectedRing,
                        width: 1,
                      ),
                    ),
                    child: isSelected
                        ? Icon(Icons.check, size: 12, color: p.onAccent)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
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
    );
  }
}

class ResultMetric extends StatelessWidget {
  const ResultMetric({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: p.scaffoldBg,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              height: 13 / 10,
              color: p.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                height: 15 / 11,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}