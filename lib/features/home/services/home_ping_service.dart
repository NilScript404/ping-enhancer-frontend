import 'package:dart_ping/dart_ping.dart';

class HomePingService {
  Future<int?> pingServer(String address) async {
    final host = _extractHost(address);
    if (host.isEmpty) return null;

    try {
      final ping = Ping(host, count: 1, timeout: 3);
      await for (final event in ping.stream) {
        if (event is PingResponse && event.time != null) {
          return event.time!.inMilliseconds;
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  String _extractHost(String address) {
    final cleaned = address.trim().replaceFirst(
      RegExp(r'^https?://'),
      '',
    );
    return cleaned.split(':').first.split('/').first;
  }
}
