import 'package:flutter/foundation.dart';
import 'package:my_app/features/features/subscription/models/subscription_history_item.dart';
import 'package:my_app/features/features/subscription/repositories/subscription_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  final SubscriptionRepository _repository;

  ProfileViewModel(this._repository);

  List<SubscriptionHistoryItem> _history = [];
  bool _isLoadingHistory = false;
  String? _historyError;

  List<SubscriptionHistoryItem> get history => _history;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get historyError => _historyError;

  Future<void> loadHistory() async {
    _isLoadingHistory = true;
    _historyError = null;
    notifyListeners();

    try {
      _history = await _repository.fetchHistory();
    } on SubscriptionApiException catch (e) {
      _historyError = e.message;
    } catch (_) {
      _historyError = 'Could not load purchase history.';
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  void clear() {
    _history = [];
    _historyError = null;
    notifyListeners();
  }
}