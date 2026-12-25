import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';

class SelectedGamesCard extends StatelessWidget {
  const SelectedGamesCard({
    super.key,
    required this.vm,
    required this.onTap,
  });

  final HomeViewModel vm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final selectedNames = vm.games
        .where((g) => vm.selectedGameProcesses.contains(g.processName))
        .map((g) => g.name)
        .toList();

    final subtitle = selectedNames.isEmpty
        ? 'All device traffic'
        : selectedNames.join(', ');

    return Material(
      color: p.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0x1A38BDF8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.sports_esports_outlined,
                  color: p.accent,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Games (${vm.selectedGameProcesses.length})',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Select',
                    style: TextStyle(
                      color: p.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right,
                    color: p.accent,
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}