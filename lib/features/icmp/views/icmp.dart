import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_app/core/data/config_repository.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/icmp/models/ping_target.dart';
import 'package:my_app/features/icmp/repositories/icmp_repository.dart';
import 'package:my_app/features/icmp/services/icmp_api_service.dart';
import 'package:my_app/features/icmp/services/icmp_ping_service.dart';
import 'package:my_app/features/icmp/viewmodels/icmp_view_model.dart';
import 'widgets/ping_summary_card.dart';
import 'widgets/results_panel.dart';
import 'widgets/server_detail_view.dart';

class IcmpScreen extends StatelessWidget {
  const IcmpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final repository = IcmpRepository(
          apiService: IcmpApiService(context.read<ConfigRepository>()),
          pingService: IcmpPingService(),
        );

        return IcmpViewModel(repository: repository)..fetchTargets();
      },
      child: const _IcmpScreenContent(),
    );
  }
}

class _IcmpScreenContent extends StatefulWidget {
  const _IcmpScreenContent();

  @override
  State<_IcmpScreenContent> createState() => _IcmpScreenContentState();
}

class _IcmpScreenContentState extends State<_IcmpScreenContent> {
  String? _detailTargetKey;
  String? _selectedTargetKey;

  Future<void> _startIcmpTest(
      BuildContext context,
      IcmpViewModel vm,
      ) async {
    if (vm.isTestingIcmp) return;
    final p = FigmaPalette.of(context);

    if (vm.targets.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'No servers are available to test.',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textPrimary),
            ),
            backgroundColor: p.cardBg,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    await vm.testAllTargets();

    if (!context.mounted) return;

    final failedCount =
        vm.targets.where((target) => target.loss >= 100).length;
    final successfulCount = vm.targets.length - failedCount;
    final currentP = FigmaPalette.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'ICMP finished: $successfulCount succeeded, $failedCount failed.',
            textAlign: TextAlign.center,
            style: TextStyle(color: currentP.textPrimary),
          ),
          backgroundColor: currentP.cardBg,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  PingTarget? _findDetailTarget(IcmpViewModel vm) {
    if (_detailTargetKey == null) return null;
    for (final target in vm.targets) {
      if (ResultsPanel.targetKey(target) == _detailTargetKey) {
        return target;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<IcmpViewModel>(
      builder: (context, vm, child) => _buildContent(context, vm),
    );
  }

  Widget _buildContent(BuildContext context, IcmpViewModel vm) {
    final p = FigmaPalette.of(context);
    final detailTarget = _findDetailTarget(vm);

    return ColoredBox(
      color: p.scaffoldBg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
          physics: const BouncingScrollPhysics(),
          child: detailTarget != null
              ? ServerDetailView(
            target: detailTarget,
            isSelected: _selectedTargetKey ==
                ResultsPanel.targetKey(detailTarget) ||
                (_selectedTargetKey == null &&
                    vm.visibleTargets.isNotEmpty &&
                    ResultsPanel.targetKey(vm.visibleTargets.first) ==
                        ResultsPanel.targetKey(detailTarget)),
            isTesting: vm.isTestingIcmp,
            onBack: () => setState(() => _detailTargetKey = null),
            onRetest: () => _startIcmpTest(context, vm),
            onToggleSelect: () => setState(() {
              _selectedTargetKey = ResultsPanel.targetKey(detailTarget);
            }),
          )
              : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PingSummaryCard(
                isTesting: vm.isTestingIcmp,
                serverCount: vm.targets.length,
                bestLabel: vm.bestTargetLabel,
                relayAverage: vm.relayAverage.round(),
                directAverage: vm.directAverage.round(),
                onTestPressed: () => _startIcmpTest(context, vm),
              ),
              const SizedBox(height: 12),
              if (vm.isLoadingTargets)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: p.accent,
                      strokeWidth: 2.5,
                    ),
                  ),
                )
              else if (vm.errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    border: Border.all(
                      color: p.danger.withValues(alpha: 0.4),
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: p.danger,
                        size: 30,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Failed to load servers',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        vm.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: vm.fetchTargets,
                        icon:
                        const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Try Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.accent,
                          foregroundColor: p.onAccent,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ResultsPanel(
                  filter: vm.filter,
                  sortMetric: vm.sortMetric,
                  ascending: vm.ascending,
                  targets: vm.visibleTargets,
                  selectedTargetKey: _selectedTargetKey,
                  onFilterChanged: vm.setFilter,
                  onSortMetricChanged: vm.setSortMetric,
                  onDirectionPressed: vm.toggleSortDirection,
                  onOpenDetails: (target) => setState(() {
                    _detailTargetKey = ResultsPanel.targetKey(target);
                  }),
                  onSelectTarget: (target) => setState(() {
                    _selectedTargetKey = ResultsPanel.targetKey(target);
                  }),
                ),
            ],
          ),
        ),
      ),
    );
  }
}