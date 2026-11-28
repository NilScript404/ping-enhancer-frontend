import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/features/home/models/game_item.dart';
import 'package:my_app/features/home/models/server_config.dart';
import 'package:my_app/features/home/repositories/home_repository.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(repository: HomeRepository())..initialize(),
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
                _ConnectionCard(vm: vm),
                const SizedBox(height: 12),
                _SelectedGamesCard(
                  vm: vm,
                  onTap: () => _showGamesSheet(context, vm),
                ),
                const SizedBox(height: 12),
                _ServersCard(vm: vm),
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

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({required this.vm});
  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    final status = vm.isConnecting
        ? 'Connecting...'
        : vm.isConnected
            ? 'Connected'
            : 'Connect';

    return Container(
      height: 195,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.vulcanCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: vm.isConnecting ? null : vm.toggleConnection,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: AppColors.jade10,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: vm.isConnecting
                          ? AppColors.sunglowYellow
                          : AppColors.caribbeanGreen,
                      width: 2,
                    ),
                    boxShadow: vm.isConnected
                        ? const [
                            BoxShadow(
                              color: AppColors.jade35,
                              blurRadius: 32,
                              spreadRadius: -8,
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (vm.isConnecting)
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.sunglowYellow,
                          ),
                        )
                      else
                        const Icon(
                          Icons.power_settings_new,
                          color: AppColors.caribbeanGreen,
                          size: 28,
                        ),
                      const SizedBox(height: 4),
                      Text(
                        status,
                        style: TextStyle(
                          color: vm.isConnecting
                              ? AppColors.sunglowYellow
                              : AppColors.turquoiseBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                vm.selectedServer?.name ?? 'No server selected',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                vm.isConnected ? vm.formattedTime : '00:00:00',
                style: const TextStyle(
                  color: AppColors.caribbeanGreen,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectedGamesCard extends StatelessWidget {
  const _SelectedGamesCard({required this.vm, required this.onTap});
  final HomeViewModel vm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.vulcanCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.mirageBorder80),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.sports_esports_outlined,
              color: AppColors.caribbeanGreen,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Games',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vm.selectedGameProcesses.isEmpty
                        ? 'All device traffic'
                        : '${vm.selectedGameProcesses.length} game(s) selected',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServersCard extends StatelessWidget {
  const _ServersCard({required this.vm});
  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.vulcanCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mirageBorder80),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Servers',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Sort by ping',
                onPressed: vm.toggleSort,
                icon: Icon(
                  Icons.sort,
                  color: vm.sortByPing
                      ? AppColors.caribbeanGreen
                      : AppColors.textMuted,
                ),
              ),
              IconButton(
                tooltip: 'Refresh ping',
                onPressed: vm.isPingingAll ? null : vm.pingAllServers,
                icon: const Icon(
                  Icons.refresh,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          TextField(
            onChanged: vm.setSearchQuery,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
            ),
            decoration: InputDecoration(
              hintText: 'Search servers...',
              hintStyle: const TextStyle(
                color: AppColors.textPlaceholder,
                fontSize: 12,
              ),
              prefixIcon: const Icon(Icons.search, size: 17),
              filled: true,
              fillColor: AppColors.bunkerBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: AppColors.mirageBorder80),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: AppColors.mirageBorder80),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final filter in ['All', 'Relay', 'Direct'])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _FilterButton(
                      title: filter,
                      selected: vm.serverFilter == filter,
                      onTap: () => vm.setServerFilter(filter),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (vm.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(
                  color: AppColors.caribbeanGreen,
                ),
              ),
            )
          else if (vm.filteredServers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No servers found.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            )
          else
            ...vm.filteredServers.map(
              (server) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ServerTile(
                  server: server,
                  selected: server.id == vm.selectedServerId,
                  onTap: () => vm.selectServer(server),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.caribbeanGreen : AppColors.bunkerBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppColors.caribbeanGreen50
                  : AppColors.mirageBorder,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? AppColors.blackPearl : AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ServerTile extends StatelessWidget {
  const _ServerTile({
    required this.server,
    required this.selected,
    required this.onTap,
  });

  final ServerConfig server;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = server.isDirect
        ? AppColors.dodgerBlue
        : AppColors.caribbeanGreen;

    return Material(
      color: selected ? AppColors.jade10 : AppColors.vulcanInnerCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.jade40 : AppColors.mirageBorder80,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.bunkerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.mirageBorder),
                ),
                child: Text(
                  server.location,
                  style: TextStyle(
                    color: accent,
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      server.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      server.displayType,
                      style: TextStyle(color: accent, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                server.pingLabel,
                style: TextStyle(
                  color: server.pingFailed
                      ? AppColors.watermelonRed
                      : AppColors.textSecondary,
                  fontFamily: 'monospace',
                  fontSize: 11,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle,
                  color: AppColors.caribbeanGreen,
                  size: 17,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
