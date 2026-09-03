import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../models/dashboard.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/page_transitions.dart';
import '../widgets/loading_widget.dart';
import '../widgets/stat_card.dart';
import 'main_shell.dart';
import 'attendance_screen.dart';
import 'fees_screen.dart';
import 'announcements_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      body: Consumer<DashboardProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const DashboardShimmer();
          }
          if (provider.error != null && provider.data == null) {
            return AppErrorWidget(
              message: provider.error!,
              onRetry: () => provider.loadDashboard(),
            );
          }
          if (provider.data == null) {
            return const DashboardShimmer();
          }

          final data = provider.data!;
          return RefreshIndicator(
            onRefresh: () => provider.loadDashboard(),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                _buildAppBar(user?.firstName ?? 'Student'),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStudentHeader(data.student),
                        const SizedBox(height: 20),
                        _buildKpiGrid(data),
                        const SizedBox(height: 20),
                        _buildTodayTimetable(data.todayTimetable),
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

  Widget _buildAppBar(String firstName) {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      floating: true,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Text(
          'Hello, $firstName',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildStudentHeader(StudentInfo student) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  '${student.firstName.isNotEmpty ? student.firstName[0] : ''}${student.lastName.isNotEmpty ? student.lastName[0] : ''}',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.displayName,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${student.gradeName} - ${student.sectionName}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    '${student.admissionNumber} | ${student.academicYear}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiGrid(DashboardResponse data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.calendar_today_rounded,
                label: 'Attendance',
                value: data.attendanceSummary.rate != null
                    ? '${data.attendanceSummary.rate}%'
                    : 'N/A',
                gradient: AppGradients.success,
                onTap: () => _navigateTo('attendance'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                icon: Icons.emoji_events_rounded,
                label: 'Grades',
                value: '${data.academicsSummary.averagePercent.toStringAsFixed(1)}%',
                gradient: AppGradients.primary,
                onTap: () => _navigateTo('grades'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.receipt_long_rounded,
                label: 'Fee Balance',
                value: formatCurrency(data.feesSummary.balance),
                gradient: AppGradients.gold,
                onTap: () => _navigateTo('fees'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                icon: Icons.campaign_rounded,
                label: 'Announcements',
                value: '${data.announcementsCount}',
                gradient: AppGradients.accent,
                onTap: () => _navigateTo('announcements'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodayTimetable(List slots) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.small,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.schedule_rounded, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Today's Classes",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _navigateTo('timetable'),
                  child: Text(
                    'See All',
                    style: GoogleFonts.inter(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (slots.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No classes scheduled today',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              )
            else
              ...slots.map((slot) => _buildTimetableSlot(slot)),
          ],
        ),
      ),
    );
  }

  Widget _buildTimetableSlot(dynamic slot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.subjectName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${slot.teacherName} | ${formatTime(slot.startTime)} - ${formatTime(slot.endTime)}',
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateTo(String screen) {
    final tabIndex = switch (screen) {
      'timetable' => 1,
      'grades' => 2,
      _ => null,
    };
    if (tabIndex != null) {
      final shell = context.findAncestorStateOfType<MainShellState>();
      shell?.switchTab(tabIndex);
    } else {
      final route = switch (screen) {
        'attendance' => SlideUpRoute(page: const AttendanceScreen()),
        'fees' => SlideUpRoute(page: const FeesScreen()),
        'announcements' => SlideUpRoute(page: const AnnouncementsScreen()),
        _ => null,
      };
      if (route != null) Navigator.push(context, route);
    }
  }
}
