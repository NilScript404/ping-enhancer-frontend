import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_app/core/data/config_repository.dart';
import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/core/settings/dns_controller.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/home/repositories/home_repository.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';
import 'widgets/connection_card.dart';
import 'widgets/selected_games_card.dart';
import 'widgets/servers_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(
        repository: HomeRepository(
          dio: context.read<ApiClient>().dio,
          configRepository: context.read<ConfigRepository>(),
        ),
        dnsController: context.read<DnsController>(),
      )..initialize(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        if (vm.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted || vm.errorMessage == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(vm.errorMessage!),
                  backgroundColor: p.cardBg,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            vm.clearError();
          });
        }

        return ColoredBox(
          color: p.scaffoldBg,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
              physics: const BouncingScrollPhysics(),
              children: [
                ConnectionCard(vm: vm),
                const SizedBox(height: 12),
                SelectedGamesCard(
                  vm: vm,
                  onTap: () => _showGamesSheet(context, vm),
                ),
                const SizedBox(height: 12),
                ServersCard(vm: vm),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGamesSheet(BuildContext context, HomeViewModel vm) {
    final temporarySelection = Set<String>.from(vm.selectedGameProcesses);
    var searchQuery = '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final p = FigmaPalette.of(context);
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final sheetBg =
            isDark ? const Color(0xFF131722) : const Color(0xFFFFFFFF);
            final footerBg =
            isDark ? const Color(0xFF0E111A) : const Color(0xFFF8FAFC);
            final handleColor =
            isDark ? const Color(0xFF45556C) : const Color(0xFF90A1B9);
            final uncheckedBorder =
            isDark ? const Color(0xFF45556C) : const Color(0xFF90A1B9);

            final query = searchQuery.trim().toLowerCase();
            final games = vm.games.where((game) {
              return game.name.toLowerCase().contains(query) ||
                  game.processName.toLowerCase().contains(query);
            }).toList();

            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.78,
                decoration: BoxDecoration(
                  color: sheetBg,
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(top: BorderSide(color: p.border)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: handleColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Selected Games',
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _sheetChip(
                            label: 'All',
                            bg: p.buttonSurface,
                            fg: p.textSecondary,
                            onTap: () => setModalState(() {
                              temporarySelection.addAll(
                                vm.games.map((g) => g.processName),
                              );
                            }),
                          ),
                          const SizedBox(width: 6),
                          _sheetChip(
                            label: 'Clear',
                            bg: p.buttonSurface,
                            fg: p.textSecondary,
                            onTap: () => setModalState(
                              temporarySelection.clear,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.close,
                                size: 18,
                                color: p.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: p.scaffoldBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, size: 15, color: p.textMuted),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                onChanged: (value) =>
                                    setModalState(() => searchQuery = value),
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 12,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                  border: InputBorder.none,
                                  hintText:
                                  'Search game name or process ID...',
                                  hintStyle: TextStyle(
                                    color: p.textSubtle,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: games.isEmpty
                          ? Center(
                        child: Text(
                          'No games found.',
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      )
                          : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        itemCount: games.length,
                        itemBuilder: (_, index) {
                          final game = games[index];
                          final selected = temporarySelection
                              .contains(game.processName);
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setModalState(() {
                                if (selected) {
                                  temporarySelection
                                      .remove(game.processName);
                                } else {
                                  temporarySelection
                                      .add(game.processName);
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 11,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: game.badgeColor
                                          .withValues(alpha: 0.14),
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      game.initials,
                                      style: TextStyle(
                                        color: game.badgeColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          game.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          game.processName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textMuted,
                                            fontSize: 11,
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? p.accent
                                          : Colors.transparent,
                                      borderRadius:
                                      BorderRadius.circular(6),
                                      border: Border.all(
                                        color: selected
                                            ? p.accent
                                            : uncheckedBorder,
                                      ),
                                    ),
                                    child: selected
                                        ? Icon(
                                      Icons.check,
                                      size: 13,
                                      color: p.onAccent,
                                    )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                      decoration: BoxDecoration(
                        color: footerBg,
                        border: Border(top: BorderSide(color: p.border)),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              height: 42,
                              padding:
                              const EdgeInsets.symmetric(horizontal: 16),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: p.buttonSurface,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                Navigator.pop(context);
                                await vm.saveSelectedGames(temporarySelection);
                              },
                              child: Container(
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: p.accent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Confirm Selected Games (${temporarySelection.length})',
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
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetChip({
    required String label,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}