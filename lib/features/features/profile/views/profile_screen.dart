import 'package:flutter/material.dart';
import 'package:my_app/core/settings/dns_controller.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/features/profile/viewmodels/profile_view_model.dart';
import 'package:my_app/features/features/subscription/models/subscription_history_item.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  final bool isLoggedIn;
  final String? username;
  final String? email;
  final String? hwid;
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
    this.hwid,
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
  bool _notificationsEnabled = true;
  bool _dnsExpanded = false;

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
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final p = FigmaPalette.of(context);

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: p.accent,
          backgroundColor: p.cardBg,
          onRefresh: widget.isLoggedIn ? vm.loadHistory : () async {},
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              _buildAccountCard(p),
              if (widget.isLoggedIn) ...[
                const SizedBox(height: 12),
                _buildHistoryCard(vm, p),
              ],
              const SizedBox(height: 12),
              _buildSettingsCard(p),
              if (widget.isLoggedIn) ...[
                const SizedBox(height: 12),
                _buildActionsCard(p),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountCard(FigmaPalette p) {
    final hasPaidPlan =
        widget.activePlanName != null && widget.activePlanName!.isNotEmpty;
    final subtitleText = hasPaidPlan
        ? '${widget.activePlanName!} · ${widget.isUnlimited ? 'Unlimited' : (widget.trafficLabel ?? 'Active')}'
        : 'Free Tier · ${widget.trafficLabel ?? '500 MB'}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: widget.isLoggedIn
          ? Column(
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.accentSoftBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_outline,
                    color: p.accent,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.email?.isNotEmpty == true
                            ? widget.email!
                            : (widget.username ?? 'User'),
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleText,
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 11,
                          height: 14 / 11,
                          fontWeight: FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: widget.onLogoutTap,
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.buttonSurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Sign Out',
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11,
                        height: 14 / 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: p.borderSubtle, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Device HWID',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                    height: 14 / 11,
                  ),
                ),
                Text(
                  (widget.hwid != null && widget.hwid!.isNotEmpty)
                      ? widget.hwid!
                      : '--',
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11,
                    height: 15 / 11,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: p.accentSoftBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline,
                  color: p.accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guest Session',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Using device Free Tier configs',
                      style: TextStyle(
                        color: p.textMuted,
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
                color: p.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Text(
                  'Sign In / Register',
                  style: TextStyle(
                    color: p.onAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(ProfileViewModel vm, FigmaPalette p) {
    final recordCount = vm.history.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Purchase History',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!vm.isLoadingHistory && vm.historyError == null)
                Text(
                  '$recordCount ${recordCount == 1 ? 'Record' : 'Records'}',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                    height: 14 / 11,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (vm.isLoadingHistory)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(
                  color: p.accent,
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
                      style: TextStyle(color: p.danger, fontSize: 12),
                      textAlign: TextAlign.center,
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
                          color: p.buttonSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Retry',
                          style: TextStyle(
                            color: p.textSecondary,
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No subscription purchases yet.',
                    style: TextStyle(color: p.textMuted, fontSize: 12),
                  ),
                ),
              )
            else
              Column(
                children: vm.history.map((item) => _buildHistoryRow(item, p)).toList(),
              ),
        ],
      ),
    );
  }

  Widget _buildHistoryRow(SubscriptionHistoryItem item, FigmaPalette p) {
    final priceDisplay = item.currency == 'USD'
        ? '\$${item.price.toStringAsFixed(2)}'
        : (item.currency.isEmpty
        ? item.price.toStringAsFixed(2)
        : '${item.price.toStringAsFixed(2)} ${item.currency}');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.tier} · Unlimited',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDate(item.purchasedAt),
                  style: TextStyle(
                    color: p.textSubtle,
                    fontSize: 10,
                    height: 13 / 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                priceDisplay,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.status,
                style: TextStyle(
                  color: item.isActive ? p.accent : p.textSubtle,
                  fontSize: 10,
                  height: 13 / 10,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(FigmaPalette p) {
    final dns = context.watch<DnsController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedOptionText =
    isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1);
    final unselectedRadioBorder =
    isDark ? const Color(0xFF45556C) : const Color(0xFF90A1B9);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0x1A38BDF8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 16,
                  color: p.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enable Notifications',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Connection & quota alerts',
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        height: 14 / 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => setState(
                      () => _notificationsEnabled = !_notificationsEnabled,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 44,
                  height: 24,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: _notificationsEnabled ? p.accent : p.buttonSurface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    alignment: _notificationsEnabled
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _notificationsEnabled
                            ? p.onAccent
                            : p.textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: p.borderSubtle, width: 1),
              ),
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _dnsExpanded = !_dnsExpanded),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0x1A38BDF8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.language_rounded,
                          size: 16,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DNS Server',
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              dns.selectedPreset.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.accent,
                                fontSize: 11,
                                height: 14 / 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: p.buttonSurface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _dnsExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: _dnsExpanded ? p.accent : p.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 200),
                  crossFadeState: _dnsExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: p.scaffoldBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.border),
                      ),
                      child: Column(
                        children: List.generate(DnsController.presets.length, (i) {
                          final preset = DnsController.presets[i];
                          final selected = i == dns.selectedIndex;
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: i == DnsController.presets.length - 1 ? 0 : 2,
                            ),
                            child: GestureDetector(
                              onTap: () => dns.selectIndex(i),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                height: 32,
                                padding:
                                const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0x1A38BDF8)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        preset.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: selected
                                              ? selectedOptionText
                                              : p.textSecondary,
                                          fontSize: 12,
                                          height: 16 / 12,
                                          fontWeight: selected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 16,
                                      height: 16,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? p.accent
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: selected
                                              ? p.accent
                                              : unselectedRadioBorder,
                                          width: 1,
                                        ),
                                      ),
                                      child: selected
                                          ? Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: p.onAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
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

  Widget _buildActionsCard(FigmaPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: GestureDetector(
        onTap: widget.onDeleteAccountTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: p.danger, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Delete Account',
                  style: TextStyle(
                    color: p.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: p.danger.withValues(alpha: 0.6),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}