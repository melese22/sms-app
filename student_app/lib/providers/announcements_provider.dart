import 'package:flutter/foundation.dart';
import '../models/announcement.dart';
import '../services/portal_service.dart';

class AnnouncementsProvider extends ChangeNotifier {
  final PortalService _portalService;

  List<Announcement>? _data;
  bool _isLoading = false;
  String? _error;

  AnnouncementsProvider(this._portalService);

  List<Announcement>? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAnnouncements() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _portalService.getAnnouncements();
    } catch (e) {
      _error = 'Failed to load announcements';
    }

    _isLoading = false;
    notifyListeners();
  }
}
