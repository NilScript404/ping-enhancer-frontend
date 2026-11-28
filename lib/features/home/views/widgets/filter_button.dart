import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';

class FilterButton extends StatelessWidget {
  const FilterButton({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.caribbeanGreen : AppColors.bunkerBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppColors.caribbeanGreen50
                  : AppColors.mirageBorder,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? AppColors.blackPearl : AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
