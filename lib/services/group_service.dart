import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/study_group_model.dart';

class GroupService {
  List<StudyGroupModel> _groups = [];

  CollectionReference<Map<String, dynamic>> get _groupDocuments {
    return FirebaseFirestore.instance.collection('groups');
  }

  String get _userId {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Sign in to use study groups.');
    }
    return user.uid;
  }

  List<StudyGroupModel> getGroups() {
    return List.unmodifiable(_groups);
  }

  Stream<List<StudyGroupModel>> watchGroups() {
    final uid = _userId;

    return _groupDocuments.snapshots().map((snapshot) {
      _groups = snapshot.docs.map((document) {
        final data = document.data();
        final members = (data['memberIds'] as List).cast<String>();

        return StudyGroupModel.fromMap({
          ...data,
          'id': document.id,
          'memberCount': members.length,
          'isJoined': members.contains(uid),
        });
      }).toList()
        ..sort((a, b) => a.name.compareTo(b.name));

      return getGroups();
    });
  }

  Future<void> createGroup(
    String name,
    String description, {
    String course = '',
    int capacity = 30,
  }) async {
    name = name.trim();
    description = description.trim();
    course = course.trim();

    if (name.isEmpty || name.length > 80 ||
        description.isEmpty || description.length > 300 ||
        course.isEmpty || course.length > 30) {
      throw ArgumentError('Enter a valid group name, description, and course.');
    }

    if (capacity < 2 || capacity > 50) {
      throw ArgumentError('Capacity must be between 2 and 50.');
    }

    final uid = _userId;
    await _groupDocuments.add({
      'name': name,
      'description': description,
      'course': course,
      'capacity': capacity,
      'ownerId': uid,
      'memberIds': [uid],
    });
  }

  Future<void> toggleMembership(String id, {bool? join}) async {
    final uid = _userId;
    final reference = _groupDocuments.doc(id);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final document = await transaction.get(reference);
      final data = document.data();
      if (data == null) {
        throw StateError('This group is no longer available.');
      }

      final members = List<String>.from(data['memberIds'] as List);
      final isMember = members.contains(uid);
      final shouldJoin = join ?? !isMember;
      if (shouldJoin == isMember) return;

      if (shouldJoin) {
        if (members.length >= (data['capacity'] as int)) {
          throw StateError('This group is full.');
        }
        members.add(uid);
      } else {
        if (data['ownerId'] == uid) {
          throw StateError('The owner must stay in the group.');
        }
        members.remove(uid);
      }

      transaction.update(reference, {'memberIds': members});
    });
  }

  Future<void> removeMember(String groupId, String memberId) async {
    final uid = _userId;
    final reference = _groupDocuments.doc(groupId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final document = await transaction.get(reference);
      final data = document.data();
      if (data == null) {
        throw StateError('This group is no longer available.');
      }
      if (data['ownerId'] != uid || memberId == uid) {
        throw StateError('Only the owner can remove another member.');
      }

      final members = List<String>.from(data['memberIds'] as List);
      if (members.remove(memberId)) {
        transaction.update(reference, {'memberIds': members});
      }
    });
  }
}