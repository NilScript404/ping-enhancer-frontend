import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/features/home/viewmodels/home_view_model.dart';

class ConnectionCard extends StatelessWidget {
  const ConnectionCard({required this.vm});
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
