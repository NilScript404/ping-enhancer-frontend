import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/core/data/config_repository.dart';
import 'package:my_app/core/theme/app_theme.dart';

import 'package:my_app/features/icmp/models/ping_target.dart';
import 'package:my_app/features/icmp/repositories/icmp_repository.dart';
import 'package:my_app/features/icmp/services/icmp_api_service.dart';
import 'package:my_app/features/icmp/services/icmp_ping_service.dart';
import 'package:my_app/features/icmp/viewmodels/icmp_view_model.dart';
import 'widgets/icmp_palette.dart';
import 'widgets/ping_summary_card.dart';
import 'widgets/results_panel.dart';






/// ICMP page content only.
///
/// This widget is designed to be used inside the application's existing
/// Scaffold, AppBar/TopBar and bottomNavigationBar. It deliberately does not
/// create a MaterialApp, Scaffold, top bar, status bar or navigation bar.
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

class _IcmpScreenContent extends StatelessWidget {
  const _IcmpScreenContent();

  Future<void> _startIcmpTest(
      BuildContext context,
      IcmpViewModel vm,
      ) async {
    if (vm.isTestingIcmp) return;

    if (vm.targets.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'No servers are available to test.',
              textAlign: TextAlign.center,
            ),
            backgroundColor: Color(0xFF0E121B),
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

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'ICMP finished: $successfulCount succeeded, $failedCount failed.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFF1F5F9),
            ),
          ),
          backgroundColor: const Color(0xFF0E121B),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<IcmpViewModel>(
      builder: (context, vm, child) {
        return _buildContent(context, vm);
      },
    );
  }

  Widget _buildContent(BuildContext context, IcmpViewModel vm) {
    return ColoredBox(
      color: IcmpPalette.bunker,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: SizedBox(
              width: constraints.maxWidth > 372
                  ? 372
                  : constraints.maxWidth,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Summary card
                    PingSummaryCard(
                      isTesting: vm.isTestingIcmp,
                      serverCount: vm.targets.length,
                      bestLabel: vm.bestTargetLabel,
                      relayAverage: vm.relayAverage.round(),
                      directAverage: vm.directAverage.round(),
                      onTestPressed: () => _startIcmpTest(context, vm),
                    ),

                    const SizedBox(height: 16),

                    // Loading state
                    if (vm.isLoadingTargets)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: IcmpPalette.green,
                            strokeWidth: 2.5,
                          ),
                        ),
                      )

                    // Error state
                    else if (vm.errorMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: IcmpPalette.vulcan,
                          border: Border.all(
                            color: IcmpPalette.red.withValues(alpha: 0.4),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: IcmpPalette.red,
                              size: 30,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Failed to load servers',
                              style: TextStyle(
                                color: IcmpPalette.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              vm.errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: IcmpPalette.muted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: vm.fetchTargets,
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 16,
                              ),
                              label: const Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: IcmpPalette.green,
                                foregroundColor: IcmpPalette.blackPearl,
                                elevation: 0,
                              ),
                            ),
                          ],
                        ),
                      )

                    // Server results
                    else
                      ResultsPanel(
                        filter: vm.filter,
                        sortMetric: vm.sortMetric,
                        ascending: vm.ascending,
                        targets: vm.visibleTargets,
                        onFilterChanged: vm.setFilter,
                        onSortMetricChanged: vm.setSortMetric,
                        onDirectionPressed: vm.toggleSortDirection,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


















