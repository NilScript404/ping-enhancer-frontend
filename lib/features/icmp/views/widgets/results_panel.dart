import 'package:flutter/material.dart';
import 'package:my_app/features/icmp/views/widgets/icmp_palette.dart';
import 'package:my_app/features/icmp/models/ping_target.dart';
import 'server_result_card.dart';

class ResultsPanel extends StatelessWidget {
  const ResultsPanel({
    required this.filter,
    required this.sortMetric,
    required this.ascending,
    required this.targets,
    required this.onFilterChanged,
    required this.onSortMetricChanged,
    required this.onDirectionPressed,
  });

  final PingFilter filter;
  final SortMetric sortMetric;
  final bool ascending;
  final List<PingTarget> targets;
  final ValueChanged<PingFilter> onFilterChanged;
  final ValueChanged<SortMetric> onSortMetricChanged;
  final VoidCallback onDirectionPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: IcmpPalette.vulcan,
        border: Border.all(color: IcmpPalette.mirage80),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterTabs(selected: filter, onChanged: onFilterChanged),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  child: Row(
                    children: [
                      MetricFilter(
                        label: 'Avg Ping',
                        width: 67,
                        selected: sortMetric == SortMetric.avg,
                        onTap: () => onSortMetricChanged(SortMetric.avg),
                      ),
                      const SizedBox(width: 4),
                      MetricFilter(
                        label: 'Min Ping',
                        width: 66,
                        selected: sortMetric == SortMetric.min,
                        onTap: () => onSortMetricChanged(SortMetric.min),
                      ),
                      const SizedBox(width: 4),
                      MetricFilter(
                        label: 'Loss',
                        width: 46,
                        selected: sortMetric == SortMetric.loss,
                        onTap: () => onSortMetricChanged(SortMetric.loss),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SortDirectionButton(
                ascending: ascending,
                onPressed: onDirectionPressed,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (targets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No servers found.',
                textAlign: TextAlign.center,
                style: TextStyle(color: IcmpPalette.muted, fontSize: 12),
              ),
            )
          else
            Column(
              children: [
                for (var index = 0; index < targets.length; index++) ...[
                  ServerResultCard(target: targets[index]),
                  if (index != targets.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class FilterTabs extends StatelessWidget {
  const FilterTabs({required this.selected, required this.onChanged});

  final PingFilter selected;
  final ValueChanged<PingFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: IcmpPalette.bunker,
        border: Border.all(color: IcmpPalette.mirage80),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          FilterTab(
            label: 'All',
            selected: selected == PingFilter.all,
            onTap: () => onChanged(PingFilter.all),
          ),
          FilterTab(
            label: 'Relay',
            selected: selected == PingFilter.relay,
            onTap: () => onChanged(PingFilter.relay),
          ),
          FilterTab(
            label: 'Direct',
            selected: selected == PingFilter.direct,
            onTap: () => onChanged(PingFilter.direct),
          ),
        ],
      ),
    );
  }
}

class FilterTab extends StatelessWidget {
  const FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? IcmpPalette.green : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 30,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? IcmpPalette.blackPearl : IcmpPalette.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MetricFilter extends StatelessWidget {
  const MetricFilter({
    required this.label,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0x2600BC7D) : IcmpPalette.bunker,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: width,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? const Color(0x8000D492) : IcmpPalette.mirage,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              height: 16 / 11,
              fontWeight: FontWeight.w500,
              color: selected ? IcmpPalette.greenText : IcmpPalette.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class SortDirectionButton extends StatelessWidget {
  const SortDirectionButton({
    required this.ascending,
    required this.onPressed,
  });

  final bool ascending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: IcmpPalette.bunker,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 58,
          height: 29,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(color: IcmpPalette.mirage),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ascending ? Icons.vertical_align_top : Icons.vertical_align_bottom,
                size: 12,
                color: IcmpPalette.green,
              ),
              const SizedBox(width: 4),
              Text(
                ascending ? 'Asc' : 'Desc',
                style: const TextStyle(
                  fontSize: 10,
                  height: 16 / 11,
                  fontWeight: FontWeight.w500,
                  color: IcmpPalette.paleBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
