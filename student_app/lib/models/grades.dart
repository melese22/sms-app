class GradesResponse {
  final GradesSummary summary;
  final List<Term> terms;
  final List<ExamMark> examMarks;
  final List<ExamGroup> byExam;
  final List<SubjectGroup> bySubject;
  final List<ComputedResult> computedResults;
  final List<ComputedResult> termResults;
  final List<ComputedResult> examResults;

  GradesResponse({
    required this.summary,
    required this.terms,
    required this.examMarks,
    required this.byExam,
    required this.bySubject,
    required this.computedResults,
    required this.termResults,
    required this.examResults,
  });

  factory GradesResponse.fromJson(Map<String, dynamic> json) {
    return GradesResponse(
      summary: GradesSummary.fromJson((json['summary'] as Map<String, dynamic>?) ?? {}),
      terms: (json['terms'] as List?)
              ?.map((e) => Term.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      examMarks: (json['exam_marks'] as List?)
              ?.map((e) => ExamMark.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      byExam: (json['by_exam'] as List?)
              ?.map((e) => ExamGroup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      bySubject: (json['by_subject'] as List?)
              ?.map((e) => SubjectGroup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      computedResults: (json['computed_results'] as List?)
              ?.map((e) => ComputedResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      termResults: (json['term_results'] as List?)
              ?.map((e) => ComputedResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      examResults: (json['exam_results'] as List?)
              ?.map((e) => ComputedResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class GradesSummary {
  final int totalMarks;
  final int absentCount;
  final int passedCount;
  final int failedCount;
  final double averagePercent;

  GradesSummary({
    required this.totalMarks,
    required this.absentCount,
    required this.passedCount,
    required this.failedCount,
    required this.averagePercent,
  });

  factory GradesSummary.fromJson(Map<String, dynamic> json) {
    return GradesSummary(
      totalMarks: json['total_marks'] as int? ?? 0,
      absentCount: json['absent_count'] as int? ?? 0,
      passedCount: json['passed_count'] as int? ?? 0,
      failedCount: json['failed_count'] as int? ?? 0,
      averagePercent: (json['average_percent'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Term {
  final String id;
  final String name;
  final String academicYear;

  Term({required this.id, required this.name, required this.academicYear});

  factory Term.fromJson(Map<String, dynamic> json) {
    return Term(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      academicYear: json['academic_year'] as String? ?? '',
    );
  }
}

class ExamMark {
  final String examName;
  final String examType;
  final String? examDate;
  final String subjectName;
  final String subjectId;
  final String score;
  final String maxScore;
  final String passScore;
  final double percent;
  final String? letterGrade;
  final bool isAbsent;
  final bool isPassed;
  final bool passed;
  final String markStatus;
  final String? recordedAt;

  ExamMark({
    required this.examName,
    required this.examType,
    this.examDate,
    required this.subjectName,
    required this.subjectId,
    required this.score,
    required this.maxScore,
    required this.passScore,
    required this.percent,
    this.letterGrade,
    required this.isAbsent,
    required this.isPassed,
    required this.passed,
    required this.markStatus,
    this.recordedAt,
  });

  factory ExamMark.fromJson(Map<String, dynamic> json) {
    return ExamMark(
      examName: json['exam_name'] as String? ?? '',
      examType: json['exam_type'] as String? ?? '',
      examDate: json['exam_date'] as String?,
      subjectName: json['subject_name'] as String? ?? '',
      subjectId: json['subject_id'] as String? ?? '',
      score: json['score']?.toString() ?? '0',
      maxScore: json['max_score']?.toString() ?? '0',
      passScore: json['pass_score']?.toString() ?? '0',
      percent: (json['percent'] as num?)?.toDouble() ?? 0.0,
      letterGrade: json['letter_grade'] as String?,
      isAbsent: json['is_absent'] as bool? ?? false,
      isPassed: json['is_passed'] as bool? ?? false,
      passed: json['passed'] as bool? ?? false,
      markStatus: json['mark_status'] as String? ?? '',
      recordedAt: json['recorded_at'] as String?,
    );
  }
}

class ExamGroup {
  final String examId;
  final String examName;
  final String examType;
  final String? examDate;
  final String termName;
  final String termId;
  final List<ExamMark> subjects;

  ExamGroup({
    required this.examId,
    required this.examName,
    required this.examType,
    this.examDate,
    required this.termName,
    required this.termId,
    required this.subjects,
  });

  factory ExamGroup.fromJson(Map<String, dynamic> json) {
    return ExamGroup(
      examId: json['exam_id'] as String? ?? '',
      examName: json['exam_name'] as String? ?? '',
      examType: json['exam_type'] as String? ?? '',
      examDate: json['exam_date'] as String?,
      termName: json['term_name'] as String? ?? '',
      termId: json['term_id'] as String? ?? '',
      subjects: (json['subjects'] as List?)
              ?.map((e) => ExamMark.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class SubjectGroup {
  final String subjectId;
  final String subjectName;
  final List<ExamMark> marks;
  final double avgPercent;

  SubjectGroup({
    required this.subjectId,
    required this.subjectName,
    required this.marks,
    required this.avgPercent,
  });

  factory SubjectGroup.fromJson(Map<String, dynamic> json) {
    return SubjectGroup(
      subjectId: json['subject_id'] as String? ?? '',
      subjectName: json['subject_name'] as String? ?? '',
      marks: (json['marks'] as List?)
              ?.map((e) => ExamMark.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      avgPercent: (json['avg_percent'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ComputedResult {
  final String? subjectName;
  final String? percentage;
  final String? gradeLetter;
  final String? gpaPoints;
  final int? rankInClass;
  final int? rankInGrade;
  final String resultScope;
  final String? termName;
  final String? termId;

  ComputedResult({
    this.subjectName,
    this.percentage,
    this.gradeLetter,
    this.gpaPoints,
    this.rankInClass,
    this.rankInGrade,
    required this.resultScope,
    this.termName,
    this.termId,
  });

  factory ComputedResult.fromJson(Map<String, dynamic> json) {
    return ComputedResult(
      subjectName: json['subject_name'] as String?,
      percentage: json['percentage'] as String?,
      gradeLetter: json['grade_letter'] as String?,
      gpaPoints: json['gpa_points'] as String?,
      rankInClass: json['rank_in_class'] as int?,
      rankInGrade: json['rank_in_grade'] as int?,
      resultScope: json['result_scope'] as String? ?? '',
      termName: json['term_name'] as String?,
      termId: json['term_id'] as String?,
    );
  }
}
