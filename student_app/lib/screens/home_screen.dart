import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../models/dashboard.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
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
      appBar: AppBar(
        title: Text('Hello, ${user?.firstName ?? 'Student'}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<DashboardProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const LoadingWidget(message: 'Loading dashboard...');
          }
          if (provider.error != null && provider.data == null) {
            return AppErrorWidget(message: provider.error!, onRetry: () => provider.loadDashboard());
          }

          final data = provider.data!;
          return RefreshIndicator(
            onRefresh: () => provider.loadDashboard(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildStudentHeader(data.student),
                const SizedBox(height: 16),
                _buildKpiRow(data),
                const SizedBox(height: 16),
                _buildTodayTimetable(data.todayTimetable),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStudentHeader(StudentInfo student) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                '${student.firstName[0]}${student.lastName[0]}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.displayName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${student.gradeName} - ${student.sectionName} | ${student.admissionNumber}',
                      style: const TextStyle(color: AppColors.textSecondary)),
                  Text(student.academicYear, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiRow(DashboardResponse data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.calendar_today,
                label: 'Attendance',
                value: data.attendanceSummary.rate != null ? '${data.attendanceSummary.rate}%' : 'N/A',
                color: AppColors.success,
                onTap: () => _navigateTo('attendance'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                icon: Icons.assignment_turned_in,
                label: 'Grades',
                value: '${data.academicsSummary.averagePercent.toStringAsFixed(1)}%',
                color: AppColors.primary,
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
                icon: Icons.receipt_long,
                label: 'Fee Balance',
                value: formatCurrency(data.feesSummary.balance),
                color: AppColors.warning,
                onTap: () => _navigateTo('fees'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                icon: Icons.campaign,
                label: 'Announcements',
                value: '${data.announcementsCount}',
                color: AppColors.accent,
                onTap: () => _navigateTo('announcements'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodayTimetable(List slots) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Text("Today's Classes", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                TextButton(
                  onPressed: () => _navigateTo('timetable'),
                  child: const Text('See All'),
                ),
              ],
            ),
            if (slots.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No classes today', style: TextStyle(color: AppColors.textSecondary)),
              )
            else
              ...slots.map((slot) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(slot.subjectName, style: const TextStyle(fontWeight: FontWeight.w500)),
                              Text('${slot.teacherName} | ${formatTime(slot.startTime)} - ${formatTime(slot.endTime)}',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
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
        'attendance' => MaterialPageRoute(builder: (_) => const AttendanceScreen()),
        'fees' => MaterialPageRoute(builder: (_) => const FeesScreen()),
        'announcements' => MaterialPageRoute(builder: (_) => const AnnouncementsScreen()),
        _ => null,
      };
      if (route != null) Navigator.push(context, route);
    }
  }
}


