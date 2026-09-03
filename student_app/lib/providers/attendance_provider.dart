import 'package:flutter/foundation.dart';
import '../models/attendance.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class AttendanceProvider extends ChangeNotifier with LoadableData<AttendanceResponse> {
  final PortalService _portalService;
  int _days = 60;

  AttendanceProvider(this._portalService);

  int get days => _days;

  Future<void> loadAttendance({int days = 60}) async {
    _days = days;
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getAttendance(days: days));
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }

  @override
  void reset() {
    super.reset();
    _days = 60;
  }
}
