import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/features/features/subscription/viewmodels/subscription_view_model.dart';
import 'package:my_app/features/features/subscription/views/widgets/plan_card.dart';
import 'package:provider/provider.dart';

class PlansScreen extends StatefulWidget {
  final VoidCallback? onPurchaseSuccess;

  const PlansScreen({
    super.key,
    this.onPurchaseSuccess,
  });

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

  Future<void> _handlePurchase(String tier) async {
    final vm = context.read<SubscriptionViewModel>();
    final success = await vm.purchasePlan(tier);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '$tier plan activated!'
              : (vm.purchaseError ?? 'Purchase failed.'),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
        ),
        backgroundColor: AppColors.vulcanCard,
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (success) {
      widget.onPurchaseSuccess?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SubscriptionViewModel>();

    return Scaffold(
      backgroundColor: AppColors.bunkerBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.caribbeanGreen,
          onRefresh: vm.loadPlans,
          child: ListView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              const Text(
                'Subscription Plans',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Upgrade for unlimited traffic and priority gaming routes.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              if (vm.isLoadingPlans)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.caribbeanGreen,
                      strokeWidth: 2,
                    ),
                  ),
                )
              else if (vm.plansError != null)
                _buildMessageCard(
                  message: vm.plansError!,
                  isError: true,
                  actionLabel: 'Retry',
                  onAction: vm.loadPlans,
                )
              else if (vm.plans.isEmpty)
                  _buildMessageCard(
                    message: 'No subscription plans available right now.',
                    isError: false,
                    actionLabel: 'Refresh',
                    onAction: vm.loadPlans,
                  )
                else
                  ...vm.plans.map(
                        (plan) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: PlanCard(
                        plan: plan,
                        isHighlighted: plan.tier.toLowerCase() == 'vortex',
                        isPurchasing: vm.purchasingTier == plan.tier,
                        onPurchase: () => _handlePurchase(plan.tier),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageCard({
    required String message,
    required bool isError,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.vulcanCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isError ? AppColors.watermelonRed : AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: const TextStyle(color: AppColors.caribbeanGreen),
            ),
          ),
        ],
      ),
    );
  }
}