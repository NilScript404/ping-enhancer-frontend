import 'package:flutter/material.dart';
import 'package:my_app/features/icmp/views/widgets/icmp_palette.dart';
import 'package:my_app/features/icmp/models/ping_target.dart';

class ServerResultCard extends StatelessWidget {
  const ServerResultCard({required this.target});

  final PingTarget target;

  @override
  Widget build(BuildContext context) {
    final relay = target.isRelay;
    return Container(
      height: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: relay ? IcmpPalette.relaySurface : IcmpPalette.vulcanDark,
        border: Border.all(
          color: relay ? IcmpPalette.relayBorder : IcmpPalette.mirage80,
        ),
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
                    color: relay ? IcmpPalette.relayIconSurface : IcmpPalette.bunker,
                    border: Border.all(
                      color: relay ? IcmpPalette.relayIconBorder : IcmpPalette.mirage,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    target.countryCode,
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w700,
                      color: relay ? IcmpPalette.greenText : const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        target.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w600,
                          color: IcmpPalette.white,
                        ),
                      ),
                      Text(
                        target.type,
                        style: TextStyle(
                          fontSize: 10,
                          height: 15 / 10,
                          fontWeight: FontWeight.w500,
                          color: relay ? IcmpPalette.green : IcmpPalette.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  child: ResultMetric(
                    label: 'Min',
                    value: '${target.min} ms',
                    valueColor: IcmpPalette.green,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: ResultMetric(
                    label: 'Avg',
                    value: '${target.avg} ms',
                    valueColor: IcmpPalette.white,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: ResultMetric(
                    label: 'Max',
                    value: '${target.max} ms',
                    valueColor: IcmpPalette.yellow,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: ResultMetric(
                    label: 'Loss',
                    value: '${target.loss}%',
                    valueColor: relay ? IcmpPalette.green : IcmpPalette.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResultMetric extends StatelessWidget {
  const ResultMetric({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: IcmpPalette.bunker,
        border: Border.all(color: IcmpPalette.mirage70),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              height: 15 / 10,
              color: IcmpPalette.muted,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                height: 16 / 11,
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
