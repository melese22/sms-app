import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/profile_provider.dart';
import '../providers/resources_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_widget.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final profile = context.read<ProfileProvider>().data;
      final sectionId = profile?.sectionId;
      if (sectionId != null && sectionId.isNotEmpty) {
        context.read<ResourcesProvider>().loadResources(sectionId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer2<ResourcesProvider, ProfileProvider>(
        builder: (_, resourcesProvider, profileProvider, _) {
          final sectionId = profileProvider.data?.sectionId;

          if (sectionId == null || sectionId.isEmpty) {
            return Center(
              child: Text(
                'No section assigned',
                style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
              ),
            );
          }

          if (resourcesProvider.isLoading && (resourcesProvider.resources?.isEmpty ?? true)) {
            return const Center(child: LoadingWidget(message: 'Loading resources...'));
          }

          if (resourcesProvider.error != null && (resourcesProvider.resources?.isEmpty ?? true)) {
            return Center(
              child: AppErrorWidget(
                message: resourcesProvider.error!,
                onRetry: () => resourcesProvider.loadResources(sectionId),
              ),
            );
          }

          final resources = resourcesProvider.resources ?? [];
          return RefreshIndicator(
            onRefresh: () => resourcesProvider.loadResources(sectionId),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  title: Text(
                    'Resources',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
                  ),
                ),
                if (resources.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_open_rounded, size: 56, color: AppColors.textSecondary.withValues(alpha: 0.3)),
                          const SizedBox(height: 12),
                          Text('No resources available', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList.separated(
                      itemCount: resources.length,
                      separatorBuilder: (a, b) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _buildResourceTile(resources[i]),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildResourceTile(dynamic resource) {
    final ext = (resource.fileType ?? '').toLowerCase();
    final iconData = _getFileIcon(ext);
    final iconColor = _getFileColor(ext);
    final category = resource.categoryName ?? '';
    final source = resource.source ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.small,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(iconData, color: iconColor, size: 24),
        ),
        title: Text(
          resource.title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              category.isNotEmpty ? category : 'Resource',
              style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              source.isNotEmpty ? capitalize(source) : '',
              style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.open_in_new_rounded, color: AppColors.primary, size: 22),
          onPressed: () => _openResource(context, resource),
        ),
      ),
    );
  }

  Future<void> _openResource(BuildContext context, dynamic resource) async {
    final resourcesProvider = context.read<ResourcesProvider>();
    final access = await resourcesProvider.getAccessUrl(resource.id);
    if (access == null || access.url.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open this resource')),
        );
      }
      return;
    }
    final uri = Uri.tryParse(access.url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this resource')),
      );
    }
  }

  String capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  IconData _getFileIcon(String ext) {
    return switch (ext) {
      'pdf' => Icons.picture_as_pdf_rounded,
      'doc' || 'docx' => Icons.description_rounded,
      'ppt' || 'pptx' => Icons.slideshow_rounded,
      'xls' || 'xlsx' => Icons.table_chart_rounded,
      'jpg' || 'jpeg' || 'png' => Icons.image_rounded,
      _ => Icons.insert_drive_file_rounded,
    };
  }

  Color _getFileColor(String ext) {
    return switch (ext) {
      'pdf' => AppColors.error,
      'doc' || 'docx' => AppColors.primary,
      'ppt' || 'pptx' => AppColors.warning,
      'xls' || 'xlsx' => AppColors.success,
      'jpg' || 'jpeg' || 'png' => AppColors.primaryLight,
      _ => AppColors.textSecondary,
    };
  }
}
