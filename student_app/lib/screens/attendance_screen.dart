import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_widget.dart';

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
      backgroundColor: AppColors.background,
      body: Consumer<AttendanceProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const Center(child: LoadingWidget(message: 'Loading attendance...'));
          }
          if (provider.error != null && provider.data == null) {
            return Center(
              child: AppErrorWidget(
                message: provider.error!,
                onRetry: () => provider.loadAttendance(),
              ),
            );
          }
          if (provider.data == null) {
            return const Center(child: LoadingWidget(message: 'Loading attendance...'));
          }

          final data = provider.data!;
          return RefreshIndicator(
            onRefresh: () => provider.loadAttendance(),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  title: Text(
                    'Attendance',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummaryCard(data),
                        const SizedBox(height: 20),
                        Text(
                          'Recent Records',
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (data.recent.isEmpty)
                          _buildEmptyState()
                        else
                          ...data.recent.map((r) => _buildRecordTile(r)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(dynamic data) {
    final summary = data.summary;
    final byStatus = data.byStatus;
    final present = summary.present;
    final rate = summary.rate;
    final absent = byStatus
        .where((s) => s.status == 'absent')
        .fold<int>(0, (sum, s) => sum + s.count);
    final late = byStatus
        .where((s) => s.status == 'late')
        .fold<int>(0, (sum, s) => sum + s.count);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGradients.success,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.success.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Attendance Rate',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 8),
            Text(
              rate != null ? '$rate%' : 'N/A',
              style: GoogleFonts.poppins(fontSize: 44, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            Text(
              '${data.days} days tracked',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatBadge('Present', '$present', Icons.check_circle_rounded)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatBadge('Absent', '$absent', Icons.cancel_rounded)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatBadge('Late', '$late', Icons.access_time_rounded)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBadge(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 16),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
          Text(label, style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.7), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildRecordTile(dynamic record) {
    final status = record.status;
    final isPresent = status == 'present';
    final isLate = status == 'late';

    final color = isPresent
        ? AppColors.success
        : isLate
            ? AppColors.warning
            : AppColors.error;

    final icon = isPresent
        ? Icons.check_circle_rounded
        : isLate
            ? Icons.access_time_rounded
            : Icons.cancel_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.small,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.date,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  '${status[0].toUpperCase()}${status.substring(1)}',
                  style: GoogleFonts.inter(color: color, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.event_available_rounded, size: 56, color: AppColors.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 12),
            Text('No attendance records', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
