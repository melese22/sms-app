import 'package:flutter/foundation.dart';
import '../models/dashboard.dart';
import '../services/portal_service.dart';

class DashboardProvider extends ChangeNotifier {
  final PortalService _portalService;

  DashboardResponse? _data;
  bool _isLoading = false;
  String? _error;

  DashboardProvider(this._portalService);

  DashboardResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _portalService.getDashboard();
    } catch (e) {
      _error = 'Failed to load dashboard';
    }

    _isLoading = false;
    notifyListeners();
  }
}
