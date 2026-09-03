import 'package:flutter/foundation.dart';
import '../models/fees.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class FeesProvider extends ChangeNotifier with LoadableData<FeesResponse> {
  final PortalService _portalService;

  FeesProvider(this._portalService);

  Future<void> loadFees() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getFees());
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }
}
