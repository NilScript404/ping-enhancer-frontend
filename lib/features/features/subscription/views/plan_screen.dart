import 'package:flutter/material.dart';
import 'package:my_app/core/session/session_manager.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/features/subscription/models/subscription_plan.dart';
import 'package:my_app/features/features/subscription/viewmodels/subscription_view_model.dart';
import 'package:my_app/features/features/subscription/views/widgets/plan_card.dart';
import 'package:provider/provider.dart';

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionViewModel>().loadPlans();
    });
  }

  Future<void> _openOrderSummary(
      BuildContext context,
      SubscriptionPlan plan,
      ) async {
    final session = context.read<SessionManager>();
    if (!session.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in first to purchase a subscription.'),
        ),
      );
      return;
    }

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderSummarySheet(plan: plan),
    );

    if (confirmed != true || !context.mounted) return;

    final vm = context.read<SubscriptionViewModel>();
    final success = await vm.purchasePlan(plan.tier);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '${plan.name} plan activated!'
              : (vm.purchaseError ?? 'Failed to complete purchase.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SubscriptionViewModel>();
    final p = FigmaPalette.of(context);

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: p.accent,
          backgroundColor: p.cardBg,
          onRefresh: vm.loadPlans,
          child: _buildBody(context, vm, p),
        ),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context,
      SubscriptionViewModel vm,
      FigmaPalette p,
      ) {
    if (vm.isLoadingPlans) {
      return Center(
        child: CircularProgressIndicator(color: p.accent, strokeWidth: 2),
      );
    }

    if (vm.plansError != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 80),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.border),
            ),
            child: Column(
              children: [
                Icon(Icons.error_outline, color: p.danger, size: 32),
                const SizedBox(height: 12),
                Text(
                  vm.plansError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: vm.loadPlans,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Retry',
                      style: TextStyle(
                        color: p.onAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (vm.plans.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(
            child: Text(
              'No subscription plans available.',
              style: TextStyle(color: p.textMuted, fontSize: 13),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      itemCount: vm.plans.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final plan = vm.plans[index];
        final isPurchasingThis = vm.purchasingTier == plan.tier;

        return PlanCard(
          plan: plan,
          isLoading: isPurchasingThis,
          onSelect: () => _openOrderSummary(context, plan),
        );
      },
    );
  }
}

class _OrderSummarySheet extends StatefulWidget {
  final SubscriptionPlan plan;

  const _OrderSummarySheet({required this.plan});

  @override
  State<_OrderSummarySheet> createState() => _OrderSummarySheetState();
}

class _OrderSummarySheetState extends State<_OrderSummarySheet> {
  int _selectedMethod = 0; // 0 = Bank Card, 1 = USDT

  String get _themeName {
    switch (widget.plan.tier.toLowerCase()) {
      case 'pulse':
        return 'Pulse Kinetic';
      case 'apex':
        return 'Apex Championship';
      default:
        return 'Vortex Velocity';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final plan = widget.plan;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.accentBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Summary · Includes $_themeName',
                        style: TextStyle(color: p.accent, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${plan.name} Plan · Unlimited',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: p.buttonSurface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 16, color: p.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Summary box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: p.innerCardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  _summaryRow(p, 'Traffic Allowance', 'Unlimited'),
                  _summaryRow(p, 'Duration', '${plan.durationDays} Days'),
                  _summaryRow(
                    p,
                    'Included Theme',
                    _themeName,
                    valueColor: p.accent,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 10),
                    child: Divider(color: p.borderSubtle, height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Due',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        plan.formattedPrice,
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Payment Method',
              style: TextStyle(color: p.textMuted, fontSize: 11),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _methodTile(
                    p: p,
                    title: 'Direct Bank Card',
                    subtitle: 'Instant activation',
                    selected: _selectedMethod == 0,
                    onTap: () => setState(() => _selectedMethod = 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _methodTile(
                    p: p,
                    title: 'USDT (TRC-20)',
                    subtitle: 'Zero gateway fee',
                    selected: _selectedMethod == 1,
                    onTap: () => setState(() => _selectedMethod = 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Actions
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: p.buttonSurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Center(
                      child: Text(
                        'Back',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 15,
                            color: p.onAccent,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Purchase ${plan.name} (${plan.formattedPrice})',
                            style: TextStyle(
                              color: p.onAccent,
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
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
      FigmaPalette p,
      String label,
      String value, {
        Color? valueColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: p.textMuted, fontSize: 12)),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? p.textPrimary,
              fontSize: 12,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _methodTile({
    required FigmaPalette p,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? p.accentSoftBg : p.innerCardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? p.accentBorder : p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: p.textMuted, fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}