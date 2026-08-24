import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/grades.dart';
import '../providers/grades_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class GradesScreen extends StatefulWidget {
  const GradesScreen({super.key});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GradesProvider>().loadGrades();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grades'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          Consumer<GradesProvider>(
            builder: (_, provider, _) {
              if (provider.data == null) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                icon: const Icon(Icons.file_download),
                onSelected: (_) {
                  if (!provider.isDownloading) _downloadReportCard(provider);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'download', child: Text('Download Report Card')),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<GradesProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const LoadingWidget();
          }
          if (provider.error != null && provider.data == null) {
            return AppErrorWidget(message: provider.error!, onRetry: () => provider.loadGrades());
          }

          final data = provider.data!;
          if (data.examMarks.isEmpty && data.computedResults.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No published results yet. Your school will release grades after exams are finalized.',
                    textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadGrades(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSummaryCard(data.summary),
                const SizedBox(height: 12),
                _buildTermFilter(provider, data),
                const SizedBox(height: 8),
                _buildViewToggle(provider),
                const SizedBox(height: 12),
                if (provider.viewByExam) ..._buildByExamView(data.byExam)
                else ..._buildBySubjectView(data.bySubject),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(GradesSummary summary) {
    final avg = double.tryParse(summary.averagePercent) ?? 0;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('${avg.toStringAsFixed(1)}%', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: _avgColor(avg))),
            const SizedBox(height: 4),
            Text('Average | ${summary.totalMarks} exam(s)', style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _chip('Passed', summary.passedCount, AppColors.success),
                _chip('Failed', summary.failedCount, AppColors.error),
                _chip('Absent', summary.absentCount, AppColors.warning),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, int count, Color color) {
    return Column(
      children: [
        Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildTermFilter(GradesProvider provider, GradesResponse data) {
    return Row(
      children: [
        const Text('Term: ', style: TextStyle(fontWeight: FontWeight.w600)),
        Expanded(
          child: DropdownButton<String?>(
            value: provider.selectedTermId,
            isExpanded: true,
            hint: const Text('All Terms'),
            items: [
              const DropdownMenuItem(value: null, child: Text('All Terms')),
              ...data.terms.map((t) => DropdownMenuItem(
                    value: t.id,
                    child: Text(t.name),
                  )),
            ],
            onChanged: (v) => provider.selectTerm(v),
          ),
        ),
      ],
    );
  }

  Widget _buildViewToggle(GradesProvider provider) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => provider.toggleView(),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: provider.viewByExam ? AppColors.primary : Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('By Exam', textAlign: TextAlign.center,
                  style: TextStyle(color: provider.viewByExam ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () => provider.toggleView(),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: !provider.viewByExam ? AppColors.primary : Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('By Subject', textAlign: TextAlign.center,
                  style: TextStyle(color: !provider.viewByExam ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildByExamView(List<ExamGroup> exams) {
    if (exams.isEmpty) return [const Text('No exam data', style: TextStyle(color: AppColors.textSecondary))];
    return exams.map((exam) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(exam.examName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('${exam.examType} | ${exam.termName}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const Divider(),
            ...exam.subjects.map((m) => _markRow(m)),
          ],
        ),
      ),
    )).toList();
  }

  List<Widget> _buildBySubjectView(List<SubjectGroup> subjects) {
    if (subjects.isEmpty) return [const Text('No subject data', style: TextStyle(color: AppColors.textSecondary))];
    return subjects.map((subj) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(subj.subjectName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                Text('Avg: ${subj.avgPercent.toStringAsFixed(1)}%',
                    style: TextStyle(color: _avgColor(subj.avgPercent), fontWeight: FontWeight.w600)),
              ],
            ),
            const Divider(),
            ...subj.marks.map((m) => _markRow(m)),
          ],
        ),
      ),
    )).toList();
  }

  Widget _markRow(ExamMark mark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mark.examName, style: const TextStyle(fontSize: 13)),
                Text(mark.letterGrade != null ? 'Grade: ${mark.letterGrade}' : '',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${mark.score}/${mark.maxScore}',
                  style: TextStyle(fontWeight: FontWeight.w600, color: mark.passed ? AppColors.success : AppColors.error)),
              Text('${mark.percent.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 12, color: mark.passed ? AppColors.success : AppColors.error)),
            ],
          ),
        ],
      ),
    );
  }

  Color _avgColor(double avg) {
    if (avg >= 90) return AppColors.success;
    if (avg >= 60) return AppColors.primary;
    return AppColors.error;
  }

  Future<void> _downloadReportCard(GradesProvider provider) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Downloading report card...')),
    );

    final path = await provider.downloadReportCard(termId: provider.selectedTermId);
    if (!mounted) return;

    if (path == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Failed to download report card'),
            backgroundColor: AppColors.error,
          ),
        );
      return;
    }

    final result = await OpenFile.open(path);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(result.type == ResultType.done
              ? 'Report card downloaded'
              : 'Report card saved. Open it from your files.'),
          action: SnackBarAction(
            label: 'Share',
            onPressed: () => Share.shareXFiles([XFile(path)]),
          ),
        ),
      );
  }
}
