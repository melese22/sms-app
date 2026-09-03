import 'package:flutter/foundation.dart';
import '../models/resource.dart';
import '../services/portal_service.dart';
import '../utils/base_provider.dart';

class ResourcesProvider extends ChangeNotifier with LoadableData<List<ResourceItem>> {
  final PortalService _portalService;

  List<ResourceItem>? get resources => data;

  ResourcesProvider(this._portalService);

  Future<void> loadResources(String sectionId, {String? search}) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      setData(await _portalService.getSectionResources(sectionId, search: search));
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    }

    setLoading(false);
    notifyListeners();
  }

  Future<ResourceAccess?> getAccessUrl(String resourceId) async {
    try {
      return await _portalService.getResourceAccess(resourceId);
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
      notifyListeners();
      return null;
    }
  }
}
