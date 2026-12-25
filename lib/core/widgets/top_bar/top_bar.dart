import 'package:flutter/material.dart';
import 'package:my_app/core/session/session_manager.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:provider/provider.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onAdTap;

  const TopBar({super.key, this.onAdTap});

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final session = context.watch<SessionManager>();

    final planLabel = session.hasActiveSubscription ? 'Pro' : 'Free';
    final remainingDays = session.configs.isEmpty
        ? null
        : session.configs.first.remainingDays;
    final isUnlimited = session.configs.any((c) => c.isUnlimited);
    final trafficText = isUnlimited
        ? 'Unlimited'
        : (session.configs.isEmpty
        ? '500 MB'
        : session.configs.first.formattedTraffic);
    final adTextColor =
    isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1);

    return Container(
      color: p.scaffoldBg,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 52,
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: Row(
            children: [
              const Expanded(
                child: _BrandTitle(),
              ),
              const SizedBox(width: 6),
              // Status Pill (Plan · Days · Traffic)
              Flexible(
                flex: 0,
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        planLabel,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (remainingDays != null) ...[
                        _dot(p),
                        Text(
                          '${remainingDays}d',
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11.5,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                      _dot(p),
                      Text(
                        trafficText,
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // +Ad Pill
              GestureDetector(
                onTap: onAdTap ??
                        () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Rewarded ads coming soon.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0x2638BDF8),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x5938BDF8)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 13,
                        color: adTextColor,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '+Ad',
                        style: TextStyle(
                          color: adTextColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Switch Theme Button (Dark / Light)
              GestureDetector(
                onTap: () => context.read<ThemeController>().toggle(),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.border),
                  ),
                  child: Icon(
                    isDark
                        ? Icons.wb_sunny_outlined
                        : Icons.dark_mode_outlined,
                    size: 15,
                    color: p.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(FigmaPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        '·',
        style: TextStyle(
          color: p.textSubtle,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    return Text(
      'Ping Enhancer',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: p.textPrimary,
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
      ),
    );
  }
}