import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/announcements_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_widget.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnnouncementsProvider>().loadAnnouncements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AnnouncementsProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const Center(child: LoadingWidget(message: 'Loading announcements...'));
          }
          if (provider.error != null && provider.data == null) {
            return Center(
              child: AppErrorWidget(
                message: provider.error!,
                onRetry: () => provider.loadAnnouncements(),
              ),
            );
          }
          if (provider.data == null) {
            return const Center(child: LoadingWidget(message: 'Loading announcements...'));
          }

          final data = provider.data!;
          return RefreshIndicator(
            onRefresh: () => provider.loadAnnouncements(),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  title: Text(
                    'Announcements',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
                  ),
                ),
                if (data.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.campaign_outlined, size: 56, color: AppColors.textSecondary.withValues(alpha: 0.3)),
                          const SizedBox(height: 12),
                          Text('No announcements yet', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList.separated(
                      itemCount: data.length,
                      separatorBuilder: (a, b) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final a = data[i];
                        return _buildAnnouncementCard(a);
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnnouncementCard(dynamic announcement) {
    final isUrgent = announcement.priority == 'urgent';
    final authorName = announcement.authorName;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.small,
        border: isUrgent
            ? Border.all(color: AppColors.error.withValues(alpha: 0.3), width: 1)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (isUrgent ? AppColors.error : AppColors.primary).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isUrgent ? Icons.priority_high_rounded : Icons.campaign_rounded,
                    color: isUrgent ? AppColors.error : AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        announcement.title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (isUrgent)
                        Text(
                          'URGENT',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                            color: AppColors.error,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              announcement.content,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person_outline_rounded, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  authorName,
                  style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12),
                ),
                const Spacer(),
                Icon(Icons.access_time_rounded, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  announcement.createdAt,
                  style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
