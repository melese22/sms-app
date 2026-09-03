import 'package:flutter/foundation.dart';
import '../models/dashboard.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class DashboardProvider extends ChangeNotifier with LoadableData<DashboardResponse> {
  final PortalService _portalService;

  DashboardProvider(this._portalService);

  Future<void> loadDashboard() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getDashboard());
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }
}
