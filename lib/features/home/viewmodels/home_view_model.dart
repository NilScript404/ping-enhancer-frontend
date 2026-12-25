import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wireguard_flutter_plus/wireguard_flutter_plus.dart';

import 'package:my_app/core/settings/dns_controller.dart';
import 'package:my_app/features/home/models/game_item.dart';
import 'package:my_app/features/home/models/server_config.dart';
import 'package:my_app/features/home/repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required HomeRepository repository,
    DnsController? dnsController,
  })  : _repository = repository,
        _dnsController = dnsController {
    _repository.addConfigListener(_handleSharedConfigsChanged);
    _dnsController?.addListener(_handleDnsChanged);
  }

  final HomeRepository _repository;
  final DnsController? _dnsController;

  List<ServerConfig> _servers = [];
  List<GameItem> _games = [];
  final Set<String> _selectedGameProcesses = {};

  bool _isLoading = false;
  bool _isPingingAll = false;
  bool _vpnInitialized = false;
  bool _isDisposed = false;

  String? _errorMessage;
  String _serverFilter = 'All';
  String _searchQuery = '';
  bool _sortByPing = false;

  int? _selectedServerId;
  VpnStage _vpnStage = VpnStage.disconnected;
  Timer? _connectionTimer;
  int _secondsElapsed = 0;

  List<ServerConfig> get servers => List.unmodifiable(_servers);
  List<GameItem> get games => List.unmodifiable(_games);
  Set<String> get selectedGameProcesses =>
      Set.unmodifiable(_selectedGameProcesses);

  bool get isLoading => _isLoading;
  bool get isPingingAll => _isPingingAll;
  String? get errorMessage => _errorMessage;
  String get serverFilter => _serverFilter;
  String get searchQuery => _searchQuery;
  bool get sortByPing => _sortByPing;
  int? get selectedServerId => _selectedServerId;
  VpnStage get vpnStage => _vpnStage;

  bool get isConnected => _vpnStage == VpnStage.connected;
  bool get isConnecting =>
      _vpnStage == VpnStage.connecting ||
          _vpnStage == VpnStage.preparing ||
          _vpnStage == VpnStage.authenticating ||
          _vpnStage == VpnStage.waitingConnection ||
          _vpnStage == VpnStage.reconnect;

  ServerConfig? get selectedServer {
    for (final server in _servers) {
      if (server.id == _selectedServerId) return server;
    }
    return null;
  }

  int get secondsElapsed => _secondsElapsed;

  String get formattedTime {
    final hours = (_secondsElapsed ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((_secondsElapsed % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  List<ServerConfig> get filteredServers {
    final query = _searchQuery.trim().toLowerCase();
    final result = _servers.where((server) {
      final matchesFilter = switch (_serverFilter) {
        'Relay' => !server.isDirect,
        'Direct' => server.isDirect,
        _ => true,
      };
      final matchesSearch = query.isEmpty ||
          server.name.toLowerCase().contains(query) ||
          server.location.toLowerCase().contains(query) ||
          server.displayType.toLowerCase().contains(query) ||
          server.routeAddress.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();

    if (_sortByPing) {
      result.sort(
            (a, b) => (a.pingMs ?? 999999).compareTo(b.pingMs ?? 999999),
      );
    }
    return result;
  }

  void _handleDnsChanged() {
    if (_isDisposed || !isConnected) return;
    unawaited(_reconnectWithCurrentSettings());
  }

  Future<void> _reconnectWithCurrentSettings() async {
    await disconnectVpn();
    if (_isDisposed) return;
    await connectToSelectedServer();
  }

  void _handleSharedConfigsChanged() {
    if (_isDisposed) return;

    ServerConfig? previousSelected;
    for (final server in _servers) {
      if (server.id == _selectedServerId) {
        previousSelected = server;
        break;
      }
    }

    final nextServers = List<ServerConfig>.of(_repository.currentServers);
    ServerConfig? replacement;
    for (final server in nextServers) {
      if (server.id == _selectedServerId) {
        replacement = server;
        break;
      }
    }

    final selectedWasReplaced = previousSelected != null &&
        replacement != null &&
        (previousSelected.value != replacement.value ||
            previousSelected.routeAddress != replacement.routeAddress);
    final selectedWasRemoved = replacement == null;

    _servers = nextServers;
    if (selectedWasRemoved) {
      _selectedServerId = _servers.isEmpty ? null : _servers.first.id;
    }

    if ((selectedWasRemoved || selectedWasReplaced) &&
        (isConnected || isConnecting)) {
      unawaited(disconnectVpn());
    }
    _notify();
  }

  Future<void> initialize() async {
    await Future.wait([initializeVpn(), fetchBackendData()]);
  }

  Future<void> initializeVpn() async {
    if (_vpnInitialized) return;
    try {
      await _repository.vpnService.initialize();
      _vpnInitialized = true;
      _repository.vpnService.listen(_handleVpnStage);
      _setStage(await _repository.vpnService.currentStage());
    } catch (error) {
      _errorMessage = 'Failed to initialize VPN service: $error';
      _notify();
    }
  }

  Future<void> fetchBackendData() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final results = await Future.wait([
        _repository.fetchServers(),
        _repository.fetchGames(),
      ]);
      _servers = results[0] as List<ServerConfig>;
      _games = results[1] as List<GameItem>;

      if (_selectedServerId == null && _servers.isNotEmpty) {
        _selectedServerId = _servers.first.id;
      }
      _isLoading = false;
      _notify();
      await pingAllServers();
    } catch (error) {
      _isLoading = false;
      _errorMessage = 'Could not reach backend on port 3000: $error';
      _notify();
    }
  }

  Future<void> pingAllServers() async {
    if (_isPingingAll || _servers.isEmpty) return;
    _isPingingAll = true;
    for (final server in _servers) {
      server.isPinging = true;
      server.pingFailed = false;
    }
    _notify();

    await Future.wait(_servers.map(_pingSingleServer));
    _isPingingAll = false;
    _notify();
  }

  Future<void> _pingSingleServer(ServerConfig server) async {
    final result = await _repository.pingServer(server);
    if (_isDisposed) return;
    server.pingMs = result;
    server.pingFailed = result == null;
    server.isPinging = false;
    _notify();
  }

  Future<void> selectServer(ServerConfig server) async {
    if (_selectedServerId == server.id) return;
    final reconnect = isConnected;
    _selectedServerId = server.id;
    _notify();

    if (reconnect) {
      await disconnectVpn();
      await connectToSelectedServer();
    }
  }

  void setServerFilter(String filter) {
    _serverFilter = filter;
    _notify();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _notify();
  }

  void toggleSort() {
    _sortByPing = !_sortByPing;
    _notify();
  }

  void toggleGame(String processName) {
    if (processName.isEmpty) return;
    if (!_selectedGameProcesses.add(processName)) {
      _selectedGameProcesses.remove(processName);
    }
    _notify();
  }

  void selectAllGames() {
    _selectedGameProcesses
      ..clear()
      ..addAll(_games.map((game) => game.processName).where((p) => p.isNotEmpty));
    _notify();
  }

  void clearSelectedGames() {
    _selectedGameProcesses.clear();
    _notify();
  }

  Future<void> saveSelectedGames(Set<String> processes) async {
    final reconnect = isConnected;
    _selectedGameProcesses
      ..clear()
      ..addAll(processes.where((p) => p.isNotEmpty));
    _notify();

    if (reconnect) {
      await disconnectVpn();
      await connectToSelectedServer();
    }
  }

  Future<void> toggleConnection() async {
    if (isConnecting) return;
    if (isConnected) {
      await disconnectVpn();
    } else {
      await connectToSelectedServer();
    }
  }

  Future<void> connectToSelectedServer() async {
    if (!_vpnInitialized) await initializeVpn();

    final server = selectedServer;
    if (server == null) {
      _errorMessage = 'Select a server first.';
      _notify();
      return;
    }
    if (server.value.trim().isEmpty) {
      _errorMessage = 'Selected server has no WireGuard config.';
      _notify();
      return;
    }

    _setStage(VpnStage.connecting);
    try {
      await _repository.vpnService.connect(
        serverAddress: server.wireGuardEndpoint,
        config: server.value,
        includedApps: _selectedGameProcesses.toList(),
        customDns: _dnsController?.selectedDnsIp,
      );
    } catch (error) {
      _setStage(VpnStage.disconnected);
      _errorMessage = 'Connection failed: $error';
      _notify();
    }
  }

  Future<void> disconnectVpn() async {
    try {
      await _repository.vpnService.disconnect();
    } catch (error) {
      _errorMessage = 'Disconnect failed: $error';
    } finally {
      _stopTimer();
      _setStage(VpnStage.disconnected);
    }
  }

  void _handleVpnStage(VpnStage stage) {
    if (_isDisposed) return;
    _setStage(stage);
    if (stage == VpnStage.connected) {
      _startTimer();
    } else if (stage == VpnStage.disconnected ||
        stage == VpnStage.denied ||
        stage == VpnStage.noConnection) {
      _stopTimer();
    }
  }

  void _setStage(VpnStage stage) {
    _vpnStage = stage;
    _notify();
  }

  void _startTimer() {
    if (_connectionTimer?.isActive == true) return;
    _secondsElapsed = 0;
    _connectionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _secondsElapsed++;
      _notify();
    });
    _notify();
  }

  void _stopTimer() {
    _connectionTimer?.cancel();
    _connectionTimer = null;
    _secondsElapsed = 0;
    _notify();
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _connectionTimer?.cancel();
    _dnsController?.removeListener(_handleDnsChanged);
    _repository.removeConfigListener(_handleSharedConfigsChanged);
    _repository.vpnService.dispose();
    super.dispose();
  }
}