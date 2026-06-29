import 'package:flutter/foundation.dart';
import '../models/resource.dart';
import '../services/portal_service.dart';

class ResourcesProvider extends ChangeNotifier {
  final PortalService _portalService;

  List<ResourceItem>? _resources;
  bool _isLoading = false;
  String? _error;

  ResourcesProvider(this._portalService);

  List<ResourceItem>? get resources => _resources;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadResources(String sectionId, {String? search}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _resources = await _portalService.getSectionResources(sectionId, search: search);
    } catch (e) {
      _error = 'Failed to load resources';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<ResourceAccess?> getAccessUrl(String resourceId) async {
    try {
      return await _portalService.getResourceAccess(resourceId);
    } catch (e) {
      _error = 'Failed to open resource';
      notifyListeners();
      return null;
    }
  }
}
