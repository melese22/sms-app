import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/grades.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class GradesProvider extends ChangeNotifier with LoadableData<GradesResponse> {
  final PortalService _portalService;
  bool _isDownloading = false;
  String? _selectedTermId;
  bool _viewByExam = true;

  GradesProvider(this._portalService);

  bool get isDownloading => _isDownloading;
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
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getExams(termId: _selectedTermId));
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }

  Future<String?> downloadReportCard({String? termId}) async {
    _isDownloading = true;
    clearError();
    notifyListeners();

    try {
      final dir = await getTemporaryDirectory();
      final savePath =
          '${dir.path}/report-card-${DateTime.now().millisecondsSinceEpoch}.pdf';
      await _portalService.downloadReportCard(termId: termId, savePath: savePath);
      return savePath;
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
      return null;
    } finally {
      _isDownloading = false;
      notifyListeners();
    }
  }

  @override
  void reset() {
    super.reset();
    _isDownloading = false;
    _selectedTermId = null;
    _viewByExam = true;
  }
}
