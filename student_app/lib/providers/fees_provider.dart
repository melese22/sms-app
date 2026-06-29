import 'package:flutter/foundation.dart';
import '../models/fees.dart';
import '../services/portal_service.dart';

class FeesProvider extends ChangeNotifier {
  final PortalService _portalService;

  FeesResponse? _data;
  bool _isLoading = false;
  String? _error;

  FeesProvider(this._portalService);

  FeesResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadFees() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _portalService.getFees();
    } catch (e) {
      _error = 'Failed to load fees';
    }

    _isLoading = false;
    notifyListeners();
  }
}
