class StudentProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String admissionNumber;
  final String gender;
  final String? dateOfBirth;
  final String loginEmail;
  final String? phone;
  final String? enrollmentId;
  final String? sectionId;
  final String? academicYearId;
  final String sectionName;
  final String gradeName;
  final String? gradeId;
  final String academicYear;
  final bool yearIsCurrent;
  final String enrollmentStatus;
  final String displayName;

  StudentProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.admissionNumber,
    required this.gender,
    this.dateOfBirth,
    required this.loginEmail,
    this.phone,
    this.enrollmentId,
    this.sectionId,
    this.academicYearId,
    required this.sectionName,
    required this.gradeName,
    this.gradeId,
    required this.academicYear,
    required this.yearIsCurrent,
    required this.enrollmentStatus,
    required this.displayName,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      id: json['id'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      admissionNumber: json['admission_number'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      dateOfBirth: json['date_of_birth'] as String?,
      loginEmail: json['login_email'] as String? ?? '',
      phone: json['phone'] as String?,
      enrollmentId: json['enrollment_id'] as String?,
      sectionId: json['section_id'] as String?,
      academicYearId: json['academic_year_id'] as String?,
      sectionName: json['section_name'] as String? ?? '',
      gradeName: json['grade_name'] as String? ?? '',
      gradeId: json['grade_id'] as String?,
      academicYear: json['academic_year'] as String? ?? '',
      yearIsCurrent: json['year_is_current'] as bool? ?? false,
      enrollmentStatus: json['enrollment_status'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
    );
  }
}
