import 'package:flutter/foundation.dart';
import '../models/profile.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class ProfileProvider extends ChangeNotifier with LoadableData<StudentProfile> {
  final PortalService _portalService;
  bool _passwordChanging = false;
  String? _passwordError;

  StudentProfile? get profile => data;
  bool get passwordChanging => _passwordChanging;
  String? get passwordError => _passwordError;

  ProfileProvider(this._portalService);

  Future<void> loadProfile() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getProfile());
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _passwordChanging = true;
    _passwordError = null;
    notifyListeners();

    try {
      await _portalService.changePassword(currentPassword, newPassword);
      _passwordChanging = false;
      notifyListeners();
      return true;
    } catch (e) {
      _passwordError = e.toString().replaceFirst('Exception: ', '');
      _passwordChanging = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void reset() {
    super.reset();
    _passwordChanging = false;
    _passwordError = null;
  }
}
