import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/features/subscription/models/subscription_plan.dart';

class PlanCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final bool isActive;
  final bool isLoading;
  final VoidCallback? onSelect;

  const PlanCard({
    super.key,
    required this.plan,
    this.isActive = false,
    this.isLoading = false,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final style = _TierStyle.fromTier(plan.tier, p);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(-0.4, -0.8),
          end: const Alignment(1.0, 0.4),
          stops: const [0.4, 1.0],
          colors: [p.cardBg, style.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive ? style.accent : style.border,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Subtle decorative accent watermark in top-right (matching Figma SVG)
          Positioned(
            right: -18,
            top: -18,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.14,
                child: Icon(
                  style.watermarkIcon,
                  size: 120,
                  color: style.accent,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Tier + Unlimited + Subtitle | Price + Duration
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                plan.name,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '· Unlimited',
                                style: TextStyle(
                                  color: style.accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            plan.discountPercent > 0
                                ? '${style.tagline} · Save ${plan.discountPercent}%'
                                : style.tagline,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          plan.formattedPrice,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${plan.durationDays} Days',
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Theme swatches + Active Plan indicator
                Row(
                  children: [
                    _swatchDot(Colors.transparent, p.border),
                    const SizedBox(width: 4),
                    _swatchDot(style.swatch1, p.border),
                    const SizedBox(width: 4),
                    _swatchDot(style.swatch2, p.border),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        style.themeName,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isActive) ...[
                      Icon(Icons.check, size: 13, color: style.accent),
                      const SizedBox(width: 4),
                      Text(
                        'Active Plan',
                        style: TextStyle(
                          color: style.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                // CTA Button (40px pill)
                GestureDetector(
                  onTap: isLoading ? null : onSelect,
                  child: Container(
                    height: 40,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isActive ? p.cardBg : style.accent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isActive
                            ? style.accent.withValues(alpha: 0.4)
                            : style.accent,
                      ),
                    ),
                    child: Center(
                      child: isLoading
                          ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: isActive ? style.accent : style.onAccent,
                        ),
                      )
                          : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 14,
                            color:
                            isActive ? style.accent : style.onAccent,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            isActive
                                ? 'Renew ${plan.name} · ${plan.formattedPrice}'
                                : 'Purchase ${plan.name} · ${plan.formattedPrice}',
                            style: TextStyle(
                              color: isActive
                                  ? style.accent
                                  : style.onAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _swatchDot(Color fill, Color borderColor) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1),
      ),
    );
  }
}

class _TierStyle {
  final Color accent;
  final Color gradientEnd;
  final Color border;
  final Color onAccent;
  final Color swatch1;
  final Color swatch2;
  final String tagline;
  final String themeName;
  final IconData watermarkIcon;

  const _TierStyle({
    required this.accent,
    required this.gradientEnd,
    required this.border,
    required this.onAccent,
    required this.swatch1,
    required this.swatch2,
    required this.tagline,
    required this.themeName,
    required this.watermarkIcon,
  });

  factory _TierStyle.fromTier(String tier, FigmaPalette p) {
    switch (tier.toLowerCase()) {
      case 'pulse':
        return _TierStyle(
          accent: p.pulseAccent,
          gradientEnd: p.pulseGradientEnd,
          border: p.pulseBorder,
          onAccent: p.onPulse,
          swatch1: const Color(0xFF059669),
          swatch2: const Color(0xFF0D9488),
          tagline: 'Tactical Emerald · High-Refresh Precision',
          themeName: 'Pulse Kinetic',
          watermarkIcon: Icons.radar_rounded,
        );
      case 'apex':
        return _TierStyle(
          accent: p.apexAccent,
          gradientEnd: p.apexGradientEnd,
          border: p.apexBorder,
          onAccent: p.onApex,
          swatch1: const Color(0xFFB45309),
          swatch2: const Color(0xFFD97706),
          tagline: 'Forged Amber Gold · Tournament Tier',
          themeName: 'Apex Championship',
          watermarkIcon: Icons.workspace_premium_outlined,
        );
      case 'vortex':
      default:
        return _TierStyle(
          accent: p.vortexAccent,
          gradientEnd: p.vortexGradientEnd,
          border: p.vortexBorder,
          onAccent: p.onVortex,
          swatch1: const Color(0xFF0284C7),
          swatch2: const Color(0xFF4F46E5),
          tagline: 'Glacier Cobalt · Aerodynamic Routing',
          themeName: 'Vortex Velocity',
          watermarkIcon: Icons.cyclone_rounded,
        );
    }
  }
}