import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';

class SelectedGamesCard extends StatelessWidget {
  const SelectedGamesCard({required this.vm, required this.onTap});
  final HomeViewModel vm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.vulcanCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.mirageBorder80),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.sports_esports_outlined,
              color: AppColors.caribbeanGreen,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Games',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vm.selectedGameProcesses.isEmpty
                        ? 'All device traffic'
                        : '${vm.selectedGameProcesses.length} game(s) selected',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
