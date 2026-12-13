import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class GroupChatScreen extends StatefulWidget {
  const GroupChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  final String groupId;
  final String groupName;

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _messageController = TextEditingController();
  late final _uid = FirebaseAuth.instance.currentUser?.uid;
  late final _group = FirebaseFirestore.instance
      .collection('groups')
      .doc(widget.groupId);
  late final _membership = _group.snapshots();
  late final _messages = _group
      .collection('messages')
      .orderBy('createdAt')
      .snapshots(includeMetadataChanges: true);

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    final uid = _uid;
    if (uid == null || text.isEmpty || text.length > 500) return;

    _messageController.clear();

    try {
      await _group.collection('messages').add({
        'senderId': uid,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
        'deleted': false,
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;
      if (_messageController.text.isEmpty) {
        _messageController.text = text;
      }
      _showMessage(
        error.code == 'permission-denied'
            ? 'Group membership is required to send messages.'
            : 'Could not send the message. Please try again.',
      );
    }
  }

  Future<void> _deleteMessage(
    DocumentReference<Map<String, dynamic>> message,
  ) async {
    try {
      await message.update({'text': '', 'deleted': true});
    } on FirebaseException {
      if (mounted) _showMessage('Could not delete the message.');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.groupName} chat')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _membership,
        builder: (context, groupSnapshot) {
          if (groupSnapshot.hasError) {
            return const Center(child: Text('Could not load the group.'));
          }
          if (!groupSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final members = groupSnapshot.data!.data()?['memberIds'];
          if (_uid == null || members is! List || !members.contains(_uid)) {
            return const Center(child: Text('Only group members can open chat.'));
          }

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _messages,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Could not load group messages.'),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final messages = snapshot.data!.docs;
                      if (messages.isEmpty) {
                        return const Center(child: Text('No messages yet.'));
                      }

                      return ListView.builder(
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          final data = message.data();
                          final mine = data['senderId'] == _uid;
                          final deleted = data['deleted'] == true;
                          final pending = message.metadata.hasPendingWrites;

                          return ListTile(
                            title: Text(
                              deleted ? 'Message deleted' : data['text'] as String,
                            ),
                            subtitle: Text(
                              pending ? 'Pending sync' : (mine ? 'You' : 'Group member'),
                            ),
                            trailing: mine && !deleted && !pending
                                ? IconButton(
                                    tooltip: 'Delete message',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _deleteMessage(message.reference),
                                  )
                                : null,
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          maxLength: 500,
                          decoration: const InputDecoration(labelText: 'Message'),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Send message',
                        icon: const Icon(Icons.send),
                        onPressed: _sendMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}