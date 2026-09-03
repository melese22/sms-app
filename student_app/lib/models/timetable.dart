class TimetableResponse {
  final SectionInfo? section;
  final List<TimetableSlot> slots;

  TimetableResponse({this.section, required this.slots});

  factory TimetableResponse.fromJson(Map<String, dynamic> json) {
    return TimetableResponse(
      section: json['section'] != null
          ? SectionInfo.fromJson(json['section'] as Map<String, dynamic>)
          : null,
      slots: (json['slots'] as List?)
              ?.map((e) => TimetableSlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class SectionInfo {
  final String name;
  final String gradeName;
  final String academicYear;

  SectionInfo({
    required this.name,
    required this.gradeName,
    required this.academicYear,
  });

  factory SectionInfo.fromJson(Map<String, dynamic> json) {
    return SectionInfo(
      name: json['name'] as String? ?? '',
      gradeName: json['grade_name'] as String? ?? '',
      academicYear: json['academic_year'] as String? ?? '',
    );
  }
}

class TimetableSlot {
  final String id;
  final int dayOfWeek;
  final int periodNumber;
  final String startTime;
  final String endTime;
  final String subjectName;
  final String teacherName;

  TimetableSlot({
    required this.id,
    required this.dayOfWeek,
    required this.periodNumber,
    required this.startTime,
    required this.endTime,
    required this.subjectName,
    required this.teacherName,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    return TimetableSlot(
      id: json['id'] as String? ?? '',
      dayOfWeek: json['day_of_week'] as int? ?? 0,
      periodNumber: json['period_number'] as int? ?? 0,
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      subjectName: json['subject_name'] as String? ?? '',
      teacherName: json['teacher_name'] as String? ?? '',
    );
  }
}
