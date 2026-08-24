import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/grades.dart';
import '../services/portal_service.dart';

class GradesProvider extends ChangeNotifier {
  final PortalService _portalService;

  GradesResponse? _data;
  bool _isLoading = false;
  bool _isDownloading = false;
  String? _error;
  String? _selectedTermId;
  bool _viewByExam = true;

  GradesProvider(this._portalService);

  GradesResponse? get data => _data;
  bool get isLoading => _isLoading;
  bool get isDownloading => _isDownloading;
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

  Future<String?> downloadReportCard({String? termId}) async {
    _isDownloading = true;
    _error = null;
    notifyListeners();

    try {
      final dir = await getTemporaryDirectory();
      final savePath =
          '${dir.path}/report-card-${DateTime.now().millisecondsSinceEpoch}.pdf';
      await _portalService.downloadReportCard(termId: termId, savePath: savePath);
      return savePath;
    } catch (e) {
      _error = 'Failed to download report card';
      return null;
    } finally {
      _isDownloading = false;
      notifyListeners();
    }
  }
}
