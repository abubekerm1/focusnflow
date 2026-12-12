import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudyRoomsScreen extends StatefulWidget {
  const StudyRoomsScreen({super.key});

  @override
  State<StudyRoomsScreen> createState() => _StudyRoomsScreenState();
}

class _StudyRoomsScreenState extends State<StudyRoomsScreen> {
  static const _freshnessLimit = Duration(minutes: 15);

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _rooms;
  late final Timer _freshnessTimer;

  int _minimumCapacity = 0;
  String _amenity = '';

  @override
  void initState() {
    super.initState();
    _rooms = FirebaseFirestore.instance
        .collection('rooms')
        .snapshots(includeMetadataChanges: true);
    _freshnessTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _freshnessTimer.cancel();
    super.dispose();
  }

  List<String> _amenities(Map<String, dynamic> room) {
    final values = room['amenities'];
    return values is List ? values.whereType<String>().toList() : [];
  }

  String _status(Map<String, dynamic> room, {required bool fromCache}) {
    if (room['isAvailable'] == false) return 'Unavailable';

    final capacity = room['capacity'];
    final occupancy = room['occupancy'];
    final updatedAt = room['updatedAt'];

    if (room['isAvailable'] != true ||
        capacity is! int ||
        capacity <= 0 ||
        occupancy is! int ||
        occupancy < 0 ||
        occupancy > capacity ||
        updatedAt is! Timestamp ||
        updatedAt.toDate().isAfter(DateTime.now())) {
      return 'Occupancy unknown';
    }

    final age = DateTime.now().difference(updatedAt.toDate());
    if (fromCache || age >= _freshnessLimit) {
      return 'Stale occupancy (last known: $occupancy/$capacity)';
    }

    if (occupancy == capacity) return 'Full ($occupancy/$capacity)';
    return 'Available ($occupancy/$capacity occupied)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Rooms')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Simulated campus room data'),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Minimum room capacity',
                    hintText: 'For example, 8',
                  ),
                  onChanged: (value) {
                    setState(() {
                      _minimumCapacity = int.tryParse(value.trim()) ?? 0;
                    });
                  },
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  value: _amenity,
                  items: const [
                    DropdownMenuItem(value: '', child: Text('Any amenity')),
                    DropdownMenuItem(
                      value: 'Whiteboard',
                      child: Text('Whiteboard'),
                    ),
                    DropdownMenuItem(value: 'Outlets', child: Text('Outlets')),
                  ],
                  onChanged: (value) {
                    setState(() => _amenity = value ?? '');
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _rooms,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load study rooms.'));
                }

                final data = snapshot.data;
                if (data == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final rooms = data.docs.map((document) => document.data()).where(
                  (room) {
                    final capacity = room['capacity'];
                    return (_minimumCapacity <= 0 ||
                            (capacity is int && capacity >= _minimumCapacity)) &&
                        (_amenity.isEmpty || _amenities(room).contains(_amenity));
                  },
                ).toList();

                if (rooms.isEmpty) {
                  return Center(
                    child: Text(
                      data.metadata.isFromCache
                          ? 'No matching rooms in the local cache.'
                          : 'No rooms match your filters.',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: rooms.length,
                  itemBuilder: (context, index) {
                    final room = rooms[index];
                    final amenities = _amenities(room);
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.meeting_room_outlined),
                        title: Text(room['name'] as String? ?? 'Study room'),
                        subtitle: Text(
                          '${_status(room, fromCache: data.metadata.isFromCache)}'
                          '\n${amenities.isEmpty ? 'No amenities listed' : amenities.join(', ')}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}