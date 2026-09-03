class DashboardResponse {
  final StudentInfo student;
  final AttendanceSummary attendanceSummary;
  final FeesSummary feesSummary;
  final AcademicsSummary academicsSummary;
  final int announcementsCount;
  final List<TimetableSlot> todayTimetable;

  DashboardResponse({
    required this.student,
    required this.attendanceSummary,
    required this.feesSummary,
    required this.academicsSummary,
    required this.announcementsCount,
    required this.todayTimetable,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      student: StudentInfo.fromJson((json['student'] as Map<String, dynamic>?) ?? {}),
      attendanceSummary: AttendanceSummary.fromJson((json['attendance_summary'] as Map<String, dynamic>?) ?? {}),
      feesSummary: FeesSummary.fromJson((json['fees_summary'] as Map<String, dynamic>?) ?? {}),
      academicsSummary: AcademicsSummary.fromJson((json['academics_summary'] as Map<String, dynamic>?) ?? {}),
      announcementsCount: json['announcements_count'] as int? ?? 0,
      todayTimetable: (json['today_timetable'] as List?)
              ?.map((e) => TimetableSlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class StudentInfo {
  final String id;
  final String firstName;
  final String lastName;
  final String admissionNumber;
  final String gradeName;
  final String sectionName;
  final String academicYear;
  final String enrollmentStatus;

  StudentInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.admissionNumber,
    required this.gradeName,
    required this.sectionName,
    required this.academicYear,
    required this.enrollmentStatus,
  });

  factory StudentInfo.fromJson(Map<String, dynamic> json) {
    return StudentInfo(
      id: json['id'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      admissionNumber: json['admission_number'] as String? ?? '',
      gradeName: json['grade_name'] as String? ?? '',
      sectionName: json['section_name'] as String? ?? '',
      academicYear: json['academic_year'] as String? ?? '',
      enrollmentStatus: json['enrollment_status'] as String? ?? '',
    );
  }

  String get displayName => '$firstName $lastName';
}

class AttendanceSummary {
  final int total;
  final int present;
  final int? rate;

  AttendanceSummary({required this.total, required this.present, this.rate});

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      total: json['total'] as int? ?? 0,
      present: json['present'] as int? ?? 0,
      rate: json['rate'] as int?,
    );
  }
}

class FeesSummary {
  final int openInvoices;
  final num balance;

  FeesSummary({required this.openInvoices, required this.balance});

  factory FeesSummary.fromJson(Map<String, dynamic> json) {
    return FeesSummary(
      openInvoices: json['open_invoices'] as int? ?? 0,
      balance: (json['balance'] as num?) ?? 0,
    );
  }
}

class AcademicsSummary {
  final int publishedResults;
  final double averagePercent;
  final int computedResults;

  AcademicsSummary({
    required this.publishedResults,
    required this.averagePercent,
    required this.computedResults,
  });

  factory AcademicsSummary.fromJson(Map<String, dynamic> json) {
    return AcademicsSummary(
      publishedResults: json['published_results'] as int? ?? 0,
      averagePercent: (json['average_percent'] as num?)?.toDouble() ?? 0.0,
      computedResults: json['computed_results'] as int? ?? 0,
    );
  }
}

class TimetableSlot {
  final int periodNumber;
  final String subjectName;
  final String startTime;
  final String endTime;
  final String teacherName;

  TimetableSlot({
    required this.periodNumber,
    required this.subjectName,
    required this.startTime,
    required this.endTime,
    required this.teacherName,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    return TimetableSlot(
      periodNumber: json['period_number'] as int? ?? 0,
      subjectName: json['subject_name'] as String? ?? '',
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      teacherName: json['teacher_name'] as String? ?? '',
    );
  }
}
