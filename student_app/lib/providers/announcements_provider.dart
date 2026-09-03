import 'package:flutter/foundation.dart';
import '../models/announcement.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class AnnouncementsProvider extends ChangeNotifier with LoadableData<List<Announcement>> {
  final PortalService _portalService;

  AnnouncementsProvider(this._portalService);

  Future<void> loadAnnouncements() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getAnnouncements());
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }
}
