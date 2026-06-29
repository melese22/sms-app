import 'package:flutter/foundation.dart';
import '../models/timetable.dart';
import '../services/portal_service.dart';

class TimetableProvider extends ChangeNotifier {
  final PortalService _portalService;

  TimetableResponse? _data;
  bool _isLoading = false;
  String? _error;

  TimetableProvider(this._portalService);

  TimetableResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTimetable() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _portalService.getTimetable();
    } catch (e) {
      _error = 'Failed to load timetable';
    }

    _isLoading = false;
    notifyListeners();
  }
}
