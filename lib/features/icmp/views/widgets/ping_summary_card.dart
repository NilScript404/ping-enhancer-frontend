import 'package:flutter/material.dart';
import 'package:my_app/features/icmp/views/widgets/icmp_palette.dart';

class PingSummaryCard extends StatelessWidget {
  const PingSummaryCard({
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
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: IcmpPalette.vulcan,
        border: Border.all(color: IcmpPalette.mirage80),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 39,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'ICMP Server Test',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                          color: IcmpPalette.white,
                        ),
                      ),
                      Text(
                        'Gathering & testing server routes',
                        style: TextStyle(
                          fontSize: 11,
                          height: 16 / 11,
                          color: IcmpPalette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  bestLabel,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    height: 16 / 12,
                    color: IcmpPalette.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 61,
            child: Row(
              children: [
                Expanded(
                  child: SummaryMetric(
                    title: 'IR Relay Avg',
                    value: '$relayAverage ms',
                    titleColor: IcmpPalette.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SummaryMetric(
                    title: 'Direct Avg',
                    value: '$directAverage ms',
                    titleColor: IcmpPalette.blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ElevatedButton.icon(
              onPressed: (isTesting || serverCount == 0) ? null : onTestPressed,
              icon: isTesting
                  ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: IcmpPalette.blackPearl,
                ),
              )
                  : const Icon(
                Icons.wifi_tethering_rounded,
                size: 14,
                color: IcmpPalette.blackPearl,
              ),
              label: Text(
                isTesting
                    ? 'Testing all servers...'
                    : 'Test All Servers ($serverCount)',
                style: const TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: IcmpPalette.blackPearl,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: IcmpPalette.green,
                foregroundColor: IcmpPalette.blackPearl,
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
    required this.title,
    required this.value,
    required this.titleColor,
  });

  final String title;
  final String value;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: IcmpPalette.bunker,
        border: Border.all(color: IcmpPalette.mirage70),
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
              height: 16 / 11,
              color: titleColor,
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w700,
              color: IcmpPalette.white,
            ),
          ),
        ],
      ),
    );
  }
}
