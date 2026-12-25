import 'package:flutter/material.dart';
import 'package:my_app/core/theme/figma_palette.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';
import 'filter_button.dart';
import 'server_tile.dart';

class ServersCard extends StatelessWidget {
  const ServersCard({super.key, required this.vm});
  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Segmented filter pill (All | Relay | Direct)
          Container(
            height: 42,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: p.scaffoldBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                for (final filter in ['All', 'Relay', 'Direct'])
                  Expanded(
                    child: FilterButton(
                      title: filter,
                      selected: vm.serverFilter == filter,
                      onTap: () => vm.setServerFilter(filter),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Search + Sort + Ping row
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.scaffoldBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, size: 14, color: p.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onChanged: vm.setSearchQuery,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            hintText: 'Search server or location...',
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
              const SizedBox(width: 6),
              // Sort pill
              GestureDetector(
                onTap: vm.toggleSort,
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: vm.sortByPing ? p.accentSoftBg : p.scaffoldBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: vm.sortByPing ? p.accentBorder : p.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.unfold_more,
                        size: 13,
                        color: vm.sortByPing ? p.accent : p.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Sort',
                        style: TextStyle(
                          color: vm.sortByPing ? p.accent : p.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Ping pill
              GestureDetector(
                onTap: vm.isPingingAll ? null : vm.pingAllServers,
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (vm.isPingingAll)
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: p.onAccent,
                          ),
                        )
                      else
                        Icon(
                          Icons.network_check_rounded,
                          size: 14,
                          color: p.onAccent,
                        ),
                      const SizedBox(width: 4),
                      Text(
                        'Ping',
                        style: TextStyle(
                          color: p.onAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (vm.isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: CircularProgressIndicator(
                  color: p.accent,
                  strokeWidth: 2,
                ),
              ),
            )
          else if (vm.filteredServers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No servers found.',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 12),
              ),
            )
          else
            ...vm.filteredServers.map(
                  (server) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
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