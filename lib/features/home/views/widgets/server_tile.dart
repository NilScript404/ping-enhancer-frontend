import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/home/models/server_config.dart';

class ServerTile extends StatelessWidget {
  const ServerTile({
    super.key,
    required this.server,
    required this.selected,
    required this.onTap,
  });

  final ServerConfig server;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final routeColor = server.isDirect ? p.secondaryAccent : p.accent;
    final selectedCodeColor =
    isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1);
    final unselectedRing =
    isDark ? const Color(0xFF45556C) : const Color(0xFF90A1B9);

    return Material(
      color: selected ? const Color(0x1A38BDF8) : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              // Country code box (36 x 36)
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? const Color(0x3338BDF8) : p.scaffoldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? p.accentBorder : p.border,
                  ),
                ),
                child: Text(
                  server.location,
                  style: TextStyle(
                    color: selected ? selectedCodeColor : p.textSecondary,
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Server name
              Expanded(
                child: Text(
                  server.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Ping + Route type
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    server.pingLabel,
                    style: TextStyle(
                      color: server.pingFailed ? p.danger : p.textPrimary,
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    server.displayType,
                    style: TextStyle(
                      color: routeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              // Selection circle (20 x 20)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: selected ? p.accent : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? p.accent : unselectedRing,
                    width: 1,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check, size: 12, color: p.onAccent)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}