import 'package:flutter/foundation.dart';
import '../models/attendance.dart';
import '../services/portal_service.dart';

class AttendanceProvider extends ChangeNotifier {
  final PortalService _portalService;

  AttendanceResponse? _data;
  bool _isLoading = false;
  String? _error;
  int _days = 60;

  AttendanceProvider(this._portalService);

  AttendanceResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get days => _days;

  Future<void> loadAttendance({int days = 60}) async {
    _days = days;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _portalService.getAttendance(days: days);
    } catch (e) {
      _error = 'Failed to load attendance';
    }

    _isLoading = false;
    notifyListeners();
  }
}
