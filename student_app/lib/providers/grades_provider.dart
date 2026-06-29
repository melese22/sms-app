import 'package:flutter/foundation.dart';
import '../models/grades.dart';
import '../services/portal_service.dart';

class GradesProvider extends ChangeNotifier {
  final PortalService _portalService;

  GradesResponse? _data;
  bool _isLoading = false;
  String? _error;
  String? _selectedTermId;
  bool _viewByExam = true;

  GradesProvider(this._portalService);

  GradesResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedTermId => _selectedTermId;
  bool get viewByExam => _viewByExam;

  void toggleView() {
    _viewByExam = !_viewByExam;
    notifyListeners();
  }

  void selectTerm(String? termId) {
    _selectedTermId = termId;
    loadGrades();
  }

  Future<void> loadGrades() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _portalService.getExams(termId: _selectedTermId);
    } catch (e) {
      _error = 'Failed to load grades';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> downloadReportCard({String? termId}) {
    return _portalService.getReportCard(termId: termId);
  }
}
