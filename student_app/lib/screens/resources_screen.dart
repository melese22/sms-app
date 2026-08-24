import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/resources_provider.dart';
import '../providers/profile_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadResources();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadResources({String? search}) async {
    final profile = context.read<ProfileProvider>();
    if (profile.profile == null) {
      await profile.loadProfile();
      if (!mounted) return;
    }
    final sectionId = profile.profile?.sectionId;
    if (sectionId != null) {
      context.read<ResourcesProvider>().loadResources(sectionId, search: search);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resources'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ResourcesProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.resources == null) {
            return const LoadingWidget();
          }
          if (provider.error != null && provider.resources == null) {
            return AppErrorWidget(message: provider.error!, onRetry: () => _loadResources());
          }

          final resources = provider.resources ?? [];
          return RefreshIndicator(
            onRefresh: () => _loadResources(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search resources...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onSubmitted: (v) => _loadResources(search: v),
                  ),
                ),
                if (resources.isEmpty)
                  const Expanded(
                    child: Center(child: Text('No materials shared yet')),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: resources.length,
                      itemBuilder: (_, i) {
                        final r = resources[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(_fileIcon(r.fileType), color: AppColors.primary),
                            ),
                            title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                            subtitle: Text(r.categoryName, style: const TextStyle(fontSize: 12)),
                            trailing: r.isPinned ? const Icon(Icons.push_pin, size: 18, color: AppColors.primary) : null,
                            onTap: () => _openResource(r.id),
                          ),
                        );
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

  IconData _fileIcon(String? fileType) {
    return switch (fileType?.toLowerCase()) {
      'pdf' => Icons.picture_as_pdf,
      'doc' || 'docx' => Icons.description,
      'xls' || 'xlsx' => Icons.table_chart,
      'ppt' || 'pptx' => Icons.slideshow,
      'video' || 'mp4' => Icons.play_circle,
      'image' || 'png' || 'jpg' || 'jpeg' => Icons.image,
      'link' || 'url' => Icons.link,
      _ => Icons.insert_drive_file,
    };
  }

  Future<void> _openResource(String resourceId) async {
    final provider = context.read<ResourcesProvider>();
    final access = await provider.getAccessUrl(resourceId);
    if (!mounted) return;

    if (access == null || access.url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Could not open this resource'),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    try {
      final launched = await launchUrl(
        Uri.parse(access.url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open this resource')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open this resource')),
      );
    }
  }
}
