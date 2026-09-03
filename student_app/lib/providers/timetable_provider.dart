import 'package:flutter/foundation.dart';
import '../models/timetable.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class TimetableProvider extends ChangeNotifier with LoadableData<TimetableResponse> {
  final PortalService _portalService;

  TimetableProvider(this._portalService);

  Future<void> loadTimetable() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getTimetable());
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }
}
