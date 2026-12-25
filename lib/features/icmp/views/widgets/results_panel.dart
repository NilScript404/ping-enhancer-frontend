import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/icmp/models/ping_target.dart';
import 'server_result_card.dart';

class ResultsPanel extends StatelessWidget {
  const ResultsPanel({
    super.key,
    required this.filter,
    required this.sortMetric,
    required this.ascending,
    required this.targets,
    required this.selectedTargetKey,
    required this.onFilterChanged,
    required this.onSortMetricChanged,
    required this.onDirectionPressed,
    required this.onOpenDetails,
    required this.onSelectTarget,
  });

  final PingFilter filter;
  final SortMetric sortMetric;
  final bool ascending;
  final List<PingTarget> targets;
  final String? selectedTargetKey;
  final ValueChanged<PingFilter> onFilterChanged;
  final ValueChanged<SortMetric> onSortMetricChanged;
  final VoidCallback onDirectionPressed;
  final ValueChanged<PingTarget> onOpenDetails;
  final ValueChanged<PingTarget> onSelectTarget;

  static String targetKey(PingTarget t) => '${t.name}|${t.type}';

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterTabs(selected: filter, onChanged: onFilterChanged),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      MetricFilter(
                        label: 'Avg Ping',
                        selected: sortMetric == SortMetric.avg,
                        onTap: () => onSortMetricChanged(SortMetric.avg),
                      ),
                      const SizedBox(width: 4),
                      MetricFilter(
                        label: 'Min Ping',
                        selected: sortMetric == SortMetric.min,
                        onTap: () => onSortMetricChanged(SortMetric.min),
                      ),
                      const SizedBox(width: 4),
                      MetricFilter(
                        label: 'Loss',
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
          const SizedBox(height: 12),
          if (targets.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No servers found.',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 12),
              ),
            )
          else
            Column(
              children: [
                for (var index = 0; index < targets.length; index++) ...[
                  ServerResultCard(
                    target: targets[index],
                    isSelected: selectedTargetKey != null
                        ? targetKey(targets[index]) == selectedTargetKey
                        : index == 0,
                    onDetailsTap: () => onOpenDetails(targets[index]),
                    onSelectTap: () => onSelectTarget(targets[index]),
                  ),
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
  const FilterTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PingFilter selected;
  final ValueChanged<PingFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.scaffoldBg,
        border: Border.all(color: p.border),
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
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? p.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? p.onAccent : p.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class MetricFilter extends StatelessWidget {
  const MetricFilter({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedTextColor =
    isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1);

    return Material(
      color: selected ? p.accentSoftBg : p.scaffoldBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? p.accentBorder : p.border,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              height: 14 / 11,
              fontWeight: FontWeight.w500,
              color: selected ? selectedTextColor : p.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class SortDirectionButton extends StatelessWidget {
  const SortDirectionButton({
    super.key,
    required this.ascending,
    required this.onPressed,
  });

  final bool ascending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Material(
      color: p.scaffoldBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ascending
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 12,
                color: p.accent,
              ),
              const SizedBox(width: 4),
              Text(
                ascending ? 'Asc' : 'Desc',
                style: TextStyle(
                  fontSize: 11,
                  height: 14 / 11,
                  fontWeight: FontWeight.w500,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}