import 'package:flutter/foundation.dart';
import '../models/profile.dart';
import '../services/portal_service.dart';

class ProfileProvider extends ChangeNotifier {
  final PortalService _portalService;

  StudentProfile? _profile;
  bool _isLoading = false;
  String? _error;
  bool _passwordChanging = false;
  String? _passwordError;

  ProfileProvider(this._portalService);

  StudentProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get passwordChanging => _passwordChanging;
  String? get passwordError => _passwordError;

  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _portalService.getProfile();
    } catch (e) {
      _error = 'Failed to load profile';
    }

    _isLoading = false;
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
      _passwordError = 'Failed to change password. Check your current password.';
      _passwordChanging = false;
      notifyListeners();
      return false;
    }
  }
}
