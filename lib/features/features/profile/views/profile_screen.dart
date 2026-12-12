import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/features/features/profile/viewmodels/profile_view_model.dart';
import 'package:my_app/features/features/subscription/models/subscription_history_item.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  final bool isLoggedIn;
  final String? username;
  final String? email;
  final String? activePlanName;
  final bool isUnlimited;
  final String? trafficLabel;
  final int? remainingDays;
  final VoidCallback? onUpgradeTap;
  final VoidCallback? onLoginTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onDeleteAccountTap;

  const ProfileScreen({
    super.key,
    required this.isLoggedIn,
    this.username,
    this.email,
    this.activePlanName,
    this.isUnlimited = false,
    this.trafficLabel,
    this.remainingDays,
    this.onUpgradeTap,
    this.onLoginTap,
    this.onLogoutTap,
    this.onDeleteAccountTap,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ProfileViewModel>().loadHistory();
      });
    }
  }


  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isLoggedIn && widget.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ProfileViewModel>().loadHistory();
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return 'PE';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.length >= 2
        ? name.substring(0, 2).toUpperCase()
        : name.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: AppColors.bunkerBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.caribbeanGreen,
          backgroundColor: AppColors.vulcanCard,
          onRefresh: widget.isLoggedIn ? vm.loadHistory : () async {},
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              _buildAccountCard(),
              const SizedBox(height: 16),
              _buildSubscriptionCard(),
              if (widget.isLoggedIn) ...[
                const SizedBox(height: 16),
                _buildHistoryCard(vm),
                const SizedBox(height: 16),
                _buildActionsCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountCard() {
    final hasPaidPlan =
        widget.activePlanName != null && widget.activePlanName!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.vulcanCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: widget.isLoggedIn
          ? Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.jade10,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.caribbeanGreen50),
            ),
            child: Center(
              child: Text(
                _initials(widget.username),
                style: const TextStyle(
                  color: AppColors.turquoiseBlue,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.username ?? 'User',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.email != null && widget.email!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      widget.email!,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: hasPaidPlan ? AppColors.jade15 : AppColors.bunkerBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: hasPaidPlan
                    ? AppColors.caribbeanGreen50
                    : AppColors.mirageBorder80,
              ),
            ),
            child: Text(
              hasPaidPlan ? widget.activePlanName! : 'Free Tier',
              style: TextStyle(
                color: hasPaidPlan
                    ? AppColors.turquoiseBlue
                    : AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.bunkerBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.mirageBorder80),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.textMuted,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guest Session',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Using device Free Tier configs',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: widget.onLoginTap,
            child: Container(
              height: 42,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.caribbeanGreen,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(
                child: Text(
                  'Sign In / Register',
                  style: TextStyle(
                    color: AppColors.blackPearl,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionCard() {
    final hasPaidPlan =
        widget.activePlanName != null && widget.activePlanName!.isNotEmpty;
    final trafficText = widget.isUnlimited
        ? 'Unlimited'
        : (widget.trafficLabel ?? 'Free Limit');
    final daysText = widget.remainingDays != null
        ? '${widget.remainingDays} days left'
        : (hasPaidPlan ? 'Active' : 'No active plan');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.vulcanCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Subscription Status',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (widget.onUpgradeTap != null)
                GestureDetector(
                  onTap: widget.onUpgradeTap,
                  child: const Row(
                    children: [
                      Text(
                        'View Plans',
                        style: TextStyle(
                          color: AppColors.caribbeanGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.caribbeanGreen,
                        size: 16,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatPill(
                  label: 'Traffic',
                  value: trafficText,
                  highlight: widget.isUnlimited,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatPill(
                  label: 'Duration',
                  value: daysText,
                  highlight: hasPaidPlan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill({
    required String label,
    required String value,
    required bool highlight,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bunkerBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: highlight
                  ? AppColors.turquoiseBlue
                  : AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(ProfileViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.vulcanCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Purchase History',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (vm.isLoadingHistory)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.caribbeanGreen,
                  strokeWidth: 2,
                ),
              ),
            )
          else if (vm.historyError != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      vm.historyError!,
                      style: const TextStyle(
                        color: AppColors.watermelonRed,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: vm.loadHistory,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mirageButton,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'Retry',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (vm.history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No subscription purchases yet.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ),
              )
            else
              Column(
                children: vm.history.asMap().entries.map((entry) {
                  final item = entry.value;
                  final isLast = entry.key == vm.history.length - 1;
                  return Column(
                    children: [
                      _buildHistoryRow(item),
                      if (!isLast)
                        const Divider(color: AppColors.mirageBorder80, height: 1),
                    ],
                  );
                }).toList(),
              ),
        ],
      ),
    );
  }

  Widget _buildHistoryRow(SubscriptionHistoryItem item) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.isActive ? AppColors.jade10 : AppColors.bunkerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: item.isActive
                    ? AppColors.caribbeanGreen50
                    : AppColors.mirageBorder80,
              ),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 16,
              color: item.isActive
                  ? AppColors.caribbeanGreen
                  : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.tier,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _formatDate(item.purchasedAt),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.currency.isEmpty
                    ? item.price.toString()
                    : '${item.price} ${item.currency}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                item.status,
                style: TextStyle(
                  color: item.isActive
                      ? AppColors.caribbeanGreen
                      : AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.vulcanCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Icons.logout_rounded,
            label: 'Log Out',
            color: AppColors.textPrimary,
            onTap: widget.onLogoutTap,
          ),
          const Divider(color: AppColors.mirageBorder80, height: 1),
          _buildActionRow(
            icon: Icons.delete_outline_rounded,
            label: 'Delete Account',
            color: AppColors.watermelonRed,
            onTap: widget.onDeleteAccountTap,
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: color.withValues(alpha: 0.6),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}