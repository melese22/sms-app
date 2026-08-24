import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/attendance.dart';
import '../providers/attendance_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceProvider>().loadAttendance();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AttendanceProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const LoadingWidget();
          }
          if (provider.error != null && provider.data == null) {
            return AppErrorWidget(message: provider.error!, onRetry: () => provider.loadAttendance());
          }

          final data = provider.data!;
          return RefreshIndicator(
            onRefresh: () => provider.loadAttendance(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSummaryCard(data),
                const SizedBox(height: 16),
                if (data.byStatus.isNotEmpty) ...[
                  _buildByStatusChart(data.byStatus),
                  const SizedBox(height: 16),
                ],
                const Text('Recent Records', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...data.recent.take(40).map((r) => _buildRecordRow(r)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(AttendanceResponse data) {
    final rate = data.summary.rate;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('${rate ?? 0}%', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 8),
            Text('${data.summary.present} / ${data.summary.total} days present',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            Text('Last ${data.days} days', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildByStatusChart(List<AttendanceByStatus> statuses) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Breakdown', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...statuses.map((s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 12, color: _statusColor(s.status)),
                      const SizedBox(width: 8),
                      Text(capitalize(s.status), style: const TextStyle(fontSize: 14)),
                      const Spacer(),
                      Text('${s.count}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordRow(AttendanceRecord record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Icon(_statusIcon(record.status), color: _statusColor(record.status)),
        title: Text(formatDate(record.date)),
        subtitle: record.notes != null ? Text(record.notes!) : null,
        trailing: Text(capitalize(record.status), style: TextStyle(color: _statusColor(record.status), fontWeight: FontWeight.w500)),
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status.toLowerCase()) {
      'present' => AppColors.success,
      'absent' => AppColors.error,
      'late' => AppColors.warning,
      'excused' => AppColors.accent,
      _ => AppColors.textSecondary,
    };
  }

  IconData _statusIcon(String status) {
    return switch (status.toLowerCase()) {
      'present' => Icons.check_circle,
      'absent' => Icons.cancel,
      'late' => Icons.access_time,
      'excused' => Icons.info,
      _ => Icons.help,
    };
  }
}
