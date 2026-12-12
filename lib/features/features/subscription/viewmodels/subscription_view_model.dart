import 'package:flutter/foundation.dart';
import 'package:my_app/features/home/models/server_config.dart';
import 'package:my_app/features/features/subscription/models/subscription_plan.dart';
import 'package:my_app/features/features/subscription/repositories/subscription_repository.dart';

class SubscriptionViewModel extends ChangeNotifier {
  final SubscriptionRepository _repository;

  SubscriptionViewModel(this._repository, {this.onPurchaseCompleted});

  final Future<void> Function()? onPurchaseCompleted;

  List<SubscriptionPlan> _plans = [];
  bool _isLoadingPlans = false;
  String? _plansError;

  String? _purchasingTier;
  String? _purchaseError;

  List<ServerConfig> _paidConfigs = [];
  bool _hasActiveSubscription = false;

  List<SubscriptionPlan> get plans => _plans;
  bool get isLoadingPlans => _isLoadingPlans;
  String? get plansError => _plansError;
  String? get purchasingTier => _purchasingTier;
  String? get purchaseError => _purchaseError;
  List<ServerConfig> get paidConfigs => _paidConfigs;
  bool get hasActiveSubscription => _hasActiveSubscription;

  Future<void> loadPlans() async {
    _isLoadingPlans = true;
    _plansError = null;
    notifyListeners();

    try {
      _plans = await _repository.fetchPlans();
    } on SubscriptionApiException catch (e) {
      _plansError = e.message;
    } catch (_) {
      _plansError = 'Could not load plans. Please try again.';
    } finally {
      _isLoadingPlans = false;
      notifyListeners();
    }
  }

  Future<bool> purchasePlan(String tier) async {
    if (_purchasingTier != null) return false;

    _purchasingTier = tier;
    _purchaseError = null;
    notifyListeners();

    try {
      await _repository.purchasePlan(tier);
      if (onPurchaseCompleted != null) {
        await onPurchaseCompleted!.call();
        _paidConfigs = _repository.currentConfigs;
        _hasActiveSubscription = true;
        notifyListeners();
      } else {
        await loadPaidConfigs();
      }
      return true;
    } on SubscriptionApiException catch (e) {
      _purchaseError = e.message;
      return false;
    } catch (_) {
      _purchaseError = 'Purchase failed. Please try again.';
      return false;
    } finally {
      _purchasingTier = null;
      notifyListeners();
    }
  }

  /// Returns paid configs if active, or null if NO_ACTIVE_SUBSCRIPTION (caller uses Free Configs).
  Future<List<ServerConfig>?> loadPaidConfigs() async {
    try {
      final configs = await _repository.fetchPaidConfigs();
      if (configs == null) {
        _hasActiveSubscription = false;
        _paidConfigs = [];
        notifyListeners();
        return null;
      }
      _hasActiveSubscription = true;
      _paidConfigs = configs;
      notifyListeners();
      return configs;
    } catch (_) {
      _hasActiveSubscription = false;
      notifyListeners();
      rethrow;
    }
  }

  void clearSessionState() {
    _paidConfigs = [];
    _hasActiveSubscription = false;
    _purchaseError = null;
    notifyListeners();
  }
}