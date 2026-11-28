import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';
import 'package:my_app/features/home/models/server_config.dart';
import 'filter_button.dart';
import 'server_tile.dart';

class ServersCard extends StatelessWidget {
  const ServersCard({required this.vm});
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
                    child: FilterButton(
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
                child: ServerTile(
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
