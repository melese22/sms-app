class AttendanceResponse {
  final int days;
  final AttendanceSummary summary;
  final List<AttendanceByStatus> byStatus;
  final List<AttendanceRecord> recent;

  AttendanceResponse({
    required this.days,
    required this.summary,
    required this.byStatus,
    required this.recent,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      days: json['days'] as int? ?? 0,
      summary: AttendanceSummary.fromJson((json['summary'] as Map<String, dynamic>?) ?? {}),
      byStatus: (json['by_status'] as List?)
              ?.map((e) => AttendanceByStatus.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      recent: (json['recent'] as List?)
              ?.map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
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

class AttendanceByStatus {
  final String status;
  final int count;

  AttendanceByStatus({required this.status, required this.count});

  factory AttendanceByStatus.fromJson(Map<String, dynamic> json) {
    return AttendanceByStatus(
      status: json['status'] as String? ?? '',
      count: json['count'] as int? ?? 0,
    );
  }
}

class AttendanceRecord {
  final String date;
  final String status;
  final String? notes;

  AttendanceRecord({required this.date, required this.status, this.notes});

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      date: json['date'] as String? ?? '',
      status: json['status'] as String? ?? '',
      notes: json['notes'] as String?,
    );
  }
}
