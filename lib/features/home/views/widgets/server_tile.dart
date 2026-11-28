import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/features/home/models/server_config.dart';

class ServerTile extends StatelessWidget {
  const ServerTile({
    required this.server,
    required this.selected,
    required this.onTap,
  });

  final ServerConfig server;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = server.isDirect
        ? AppColors.dodgerBlue
        : AppColors.caribbeanGreen;

    return Material(
      color: selected ? AppColors.jade10 : AppColors.vulcanInnerCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.jade40 : AppColors.mirageBorder80,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.bunkerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.mirageBorder),
                ),
                child: Text(
                  server.location,
                  style: TextStyle(
                    color: accent,
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      server.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      server.displayType,
                      style: TextStyle(color: accent, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                server.pingLabel,
                style: TextStyle(
                  color: server.pingFailed
                      ? AppColors.watermelonRed
                      : AppColors.textSecondary,
                  fontFamily: 'monospace',
                  fontSize: 11,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle,
                  color: AppColors.caribbeanGreen,
                  size: 17,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
