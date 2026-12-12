// Resource browser with a link to the study room finder.
import 'package:flutter/material.dart';

import '../../models/resource_model.dart';
import '../../services/resource_service.dart';
import 'study_rooms_screen.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key, required this.resourceService});

  final ResourceService resourceService;

  @override
  Widget build(BuildContext context) {
    final resources = resourceService.getResources();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resources'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const StudyRoomsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.meeting_room_outlined),
            label: const Text('Study Rooms'),
          ),
          IconButton(
            tooltip: 'Upload resource',
            onPressed: () => _upload(context),
            icon: const Icon(Icons.upload_file_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'resources-fab',
        onPressed: () => _upload(context),
        icon: const Icon(Icons.upload_outlined),
        label: const Text('Upload'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: resources.length,
        itemBuilder: (context, index) => _ResourceCard(
          resource: resources[index],
          onDownload: () => _download(context, resources[index]),
        ),
      ),
    );
  }

  Future<void> _upload(BuildContext context) async {
    await resourceService.uploadResource();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File upload will be available after setup.'),
        ),
      );
    }
  }

  Future<void> _download(
    BuildContext context,
    ResourceModel resource,
  ) async {
    await resourceService.downloadResource(resource);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Download placeholder: ${resource.fileName}')),
      );
    }
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.resource, required this.onDownload});

  final ResourceModel resource;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE8F0FF),
          child: Icon(Icons.insert_drive_file_outlined, color: Color(0xFF2563EB)),
        ),
        title: Text(resource.title),
        subtitle: Text('${resource.fileName}\nUploaded by ${resource.uploadedBy}'),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: 'Download ${resource.fileName}',
          onPressed: onDownload,
          icon: const Icon(Icons.download_outlined),
        ),
      ),
    );
  }
}