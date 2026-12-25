import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';
import 'package:my_app/features/home/views/widgets/connection_button.dart';

class ConnectionCard extends StatelessWidget {
  const ConnectionCard({super.key, required this.vm});
  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final buttonState = vm.isConnecting
        ? ConnectionVisualState.connecting
        : vm.isConnected
        ? ConnectionVisualState.connected
        : ConnectionVisualState.idle;

    final selectedServer = vm.selectedServer;
    final pingFailed = selectedServer?.pingFailed ?? false;
    final pingColor = pingFailed ? p.danger : p.accent;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141D26) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? const Color(0xFF1E2A36)
                : const Color(0xE6E2E8F0),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Center(
                child: FigmaConnectionButton(
                  state: buttonState,
                  elapsedTime: vm.isConnected ? vm.formattedTime : '00:00:00',
                  onTap: vm.isConnecting ? null : vm.toggleConnection,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: p.borderSubtle, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      selectedServer?.name ?? 'No server selected',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SignalBars(color: pingColor),
                      const SizedBox(width: 6),
                      Text(
                        selectedServer?.pingLabel ?? '--',
                        style: TextStyle(
                          color: pingColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignalBars extends StatelessWidget {
  const _SignalBars({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 14,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _bar(4.5),
          _bar(7.5),
          _bar(10.5),
          _bar(13.5),
        ],
      ),
    );
  }

  Widget _bar(double height) {
    return Container(
      width: 2.8,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1.5),
      ),
    );
  }
}