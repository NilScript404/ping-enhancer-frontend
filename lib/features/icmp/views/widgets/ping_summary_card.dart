import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';

class PingSummaryCard extends StatelessWidget {
  const PingSummaryCard({
    super.key,
    required this.isTesting,
    required this.serverCount,
    required this.bestLabel,
    required this.relayAverage,
    required this.directAverage,
    required this.onTestPressed,
  });

  final bool isTesting;
  final int serverCount;
  final String bestLabel;
  final int relayAverage;
  final int directAverage;
  final VoidCallback onTestPressed;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ICMP Server Test',
                      style: TextStyle(
                        fontSize: 14,
                        height: 18 / 14,
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Gathering & testing server routes',
                      style: TextStyle(
                        fontSize: 11,
                        height: 14 / 11,
                        color: p.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                bestLabel,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 16 / 12,
                  color: p.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SummaryMetric(
                  title: 'IR Relay Avg',
                  value: '$relayAverage ms',
                  titleColor: p.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SummaryMetric(
                  title: 'Direct Avg',
                  value: '$directAverage ms',
                  titleColor: p.secondaryAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ElevatedButton.icon(
              onPressed: (isTesting || serverCount == 0) ? null : onTestPressed,
              icon: isTesting
                  ? SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.onAccent,
                ),
              )
                  : Icon(
                Icons.play_arrow_rounded,
                size: 16,
                color: p.onAccent,
              ),
              label: Text(
                isTesting
                    ? 'Testing all servers...'
                    : 'Start Deep ICMP Test ($serverCount Servers)',
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: p.onAccent,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.accent,
                foregroundColor: p.onAccent,
                disabledBackgroundColor: p.accent.withValues(alpha: 0.45),
                disabledForegroundColor: p.onAccent.withValues(alpha: 0.7),
                elevation: 0,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryMetric extends StatelessWidget {
  const SummaryMetric({
    super.key,
    required this.title,
    required this.value,
    required this.titleColor,
  });

  final String title;
  final String value;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.scaffoldBg,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              height: 14 / 11,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              height: 18 / 14,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}