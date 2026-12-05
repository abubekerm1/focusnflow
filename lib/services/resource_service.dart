// Mock list of shared class materials.
import '../models/resource_model.dart';

class ResourceService {
  final List<ResourceModel> _resources = const [
    ResourceModel(
      id: 'r1',
      title: 'Calculus II formula sheet',
      fileName: 'calculus_formulas.pdf',
      uploadedBy: 'Maya Chen',
    ),
    ResourceModel(
      id: 'r2',
      title: 'World history lecture notes',
      fileName: 'week_6_notes.docx',
      uploadedBy: 'Jordan Lee',
    ),
    ResourceModel(
      id: 'r3',
      title: 'Psychology research guide',
      fileName: 'research_guide.pdf',
      uploadedBy: 'Alex Rivera',
    ),
  ];

  List<ResourceModel> getResources() {
    // TODO: Replace with a Firestore query for resources.
    return List.unmodifiable(_resources);
  }

  Future<void> uploadResource() async {
    // TODO: Pick a file, upload it to Firebase Storage, and save its metadata.
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }

  Future<void> downloadResource(ResourceModel resource) async {
    // TODO: Download the file from its Firebase Storage URL.
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
