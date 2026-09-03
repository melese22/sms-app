import 'api_client.dart';
import '../models/dashboard.dart';
import '../models/profile.dart';
import '../models/timetable.dart';
import '../models/attendance.dart';
import '../models/grades.dart';
import '../models/fees.dart';
import '../models/announcement.dart';
import '../models/resource.dart';
import '../models/change_password.dart';

class PortalService {
  final ApiClient _apiClient;

  PortalService(this._apiClient);

  Future<DashboardResponse> getDashboard() async {
    final response = await _apiClient.get('/student-portal/dashboard');
    return DashboardResponse.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<StudentProfile> getProfile() async {
    final response = await _apiClient.get('/student-portal/profile');
    return StudentProfile.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<TimetableResponse> getTimetable() async {
    final response = await _apiClient.get('/student-portal/timetable');
    return TimetableResponse.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<AttendanceResponse> getAttendance({int days = 60}) async {
    final response = await _apiClient.get('/student-portal/attendance', queryParameters: {'days': days});
    return AttendanceResponse.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<GradesResponse> getExams({String? termId}) async {
    final params = <String, dynamic>{};
    if (termId != null) params['term_id'] = termId;
    final response = await _apiClient.get('/student-portal/exams', queryParameters: params);
    return GradesResponse.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> downloadReportCard({String? termId, required String savePath}) async {
    final params = <String, dynamic>{};
    if (termId != null) params['term_id'] = termId;
    await _apiClient.download('/student-portal/report-card', savePath, queryParameters: params);
  }

  Future<FeesResponse> getFees() async {
    final response = await _apiClient.get('/student-portal/fees');
    return FeesResponse.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<List<Announcement>> getAnnouncements() async {
    final response = await _apiClient.get('/student-portal/announcements');
    return (response.data['data'] as List)
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    final request = ChangePasswordRequest(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    await _apiClient.post('/student-portal/change-password', data: request.toJson());
  }

  Future<List<ResourceItem>> getSectionResources(String sectionId, {String? search, int limit = 40}) async {
    final params = <String, dynamic>{'limit': limit};
    if (search != null) params['search'] = search;
    final response = await _apiClient.get('/resources/section/$sectionId', queryParameters: params);
    return (response.data['data'] as List)
        .map((e) => ResourceItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ResourceAccess> getResourceAccess(String resourceId, {String action = 'view'}) async {
    final response = await _apiClient.get('/resources/$resourceId/access', queryParameters: {'action': action});
    return ResourceAccess.fromJson(response.data['data'] as Map<String, dynamic>);
  }
}
