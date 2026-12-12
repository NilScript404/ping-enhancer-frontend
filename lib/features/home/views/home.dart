import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/core/data/config_repository.dart';
import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/features/home/models/game_item.dart';
import 'package:my_app/features/home/models/server_config.dart';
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
      )..initialize(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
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
                  backgroundColor: AppColors.vulcanCard,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            vm.clearError();
          });
        }

        return ColoredBox(
          color: AppColors.bunkerBg,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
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
            final query = searchQuery.trim().toLowerCase();
            final games = vm.games.where((game) {
              return game.name.toLowerCase().contains(query) ||
                  game.processName.toLowerCase().contains(query);
            }).toList();

            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                height: MediaQuery.of(context).size.height * .85,
                decoration: const BoxDecoration(
                  color: AppColors.vulcanSheet,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.fiord,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Selected Games',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => setModalState(() {
                              temporarySelection.addAll(
                                vm.games.map((g) => g.processName),
                              );
                            }),
                            child: const Text('All'),
                          ),
                          TextButton(
                            onPressed: () => setModalState(
                              temporarySelection.clear,
                            ),
                            child: const Text('Clear'),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        onChanged: (value) =>
                            setModalState(() => searchQuery = value),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search game name or process ID...',
                          hintStyle: const TextStyle(
                            color: AppColors.textPlaceholder,
                            fontSize: 12,
                          ),
                          prefixIcon: const Icon(Icons.search, size: 18),
                          filled: true,
                          fillColor: AppColors.bunkerBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: AppColors.mirageBorder80,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: AppColors.mirageBorder80,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: games.isEmpty
                          ? const Center(
                              child: Text(
                                'No games found.',
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            )
                          : ListView.builder(
                              itemCount: games.length,
                              itemBuilder: (_, index) {
                                final game = games[index];
                                final selected = temporarySelection
                                    .contains(game.processName);
                                return CheckboxListTile(
                                  value: selected,
                                  activeColor: AppColors.caribbeanGreen,
                                  title: Text(
                                    game.name,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  subtitle: Text(
                                    game.processName,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 10,
                                    ),
                                  ),
                                  secondary: CircleAvatar(
                                    backgroundColor: game.badgeColor,
                                    child: Text(
                                      game.initials,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    setModalState(() {
                                      if (value == true) {
                                        temporarySelection.add(game.processName);
                                      } else {
                                        temporarySelection.remove(game.processName);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                await vm.saveSelectedGames(temporarySelection);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.caribbeanGreen,
                                foregroundColor: AppColors.blackPearl,
                              ),
                              child: const Text('Apply Selection'),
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
}