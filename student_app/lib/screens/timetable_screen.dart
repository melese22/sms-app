import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timetable.dart';
import '../providers/timetable_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int _selectedDay = DateTime.now().weekday;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TimetableProvider>().loadTimetable();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<TimetableProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const LoadingWidget();
          }
          if (provider.error != null && provider.data == null) {
            return AppErrorWidget(message: provider.error!, onRetry: () => provider.loadTimetable());
          }

          final data = provider.data!;
          if (data.section == null) {
            return const Center(child: Text('Not enrolled in a class yet'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadTimetable(),
            child: Column(
              children: [
                _buildSectionHeader(data.section!),
                _buildDaySelector(),
                Expanded(child: _buildSlotsForDay(data.slots)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(SectionInfo section) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: AppColors.primaryLight.withValues(alpha: 0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${section.gradeName} - ${section.name}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(width: 8),
          Text('(${section.academicYear})', style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      height: 48,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        itemBuilder: (_, i) {
          final dayNum = i + 1;
          return GestureDetector(
            onTap: () => setState(() => _selectedDay = dayNum),
            child: Container(
              width: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _selectedDay == dayNum ? AppColors.primary : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                days[i],
                style: TextStyle(
                  fontWeight: _selectedDay == dayNum ? FontWeight.bold : FontWeight.normal,
                  color: _selectedDay == dayNum ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSlotsForDay(List slots) {
    final daySlots = slots.where((s) => s.dayOfWeek == _selectedDay).toList()
      ..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));

    if (daySlots.isEmpty) {
      return const Center(child: Text('No classes on this day'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: daySlots.length,
      itemBuilder: (_, i) {
        final slot = daySlots[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
              child: Text('${slot.periodNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            title: Text(slot.subjectName, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${slot.teacherName}\n${formatTime(slot.startTime)} - ${formatTime(slot.endTime)}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
