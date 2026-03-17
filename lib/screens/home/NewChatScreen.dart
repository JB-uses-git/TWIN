import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;

  Future<void> _search() async {
    setState(() { _loading = true; _results = []; });
    final query = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: _searchController.text.trim())
        .get();
    setState(() {
      _results = query.docs.map((d) => d.data()).toList();
      _loading = false;
    });
  }

  Future<void> _startChat(Map<String, dynamic> otherUser) async {
    final me = FirebaseAuth.instance.currentUser!;
    final chatId = me.uid.compareTo(otherUser['uid']) < 0
        ? '${me.uid}_${otherUser['uid']}'
        : '${otherUser['uid']}_${me.uid}';

    await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
      'members': [me.uid, otherUser['uid']],
      'lastMessage': '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Chat')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(labelText: 'Search by username'),
                  ),
                ),
                IconButton(icon: const Icon(Icons.search), onPressed: _search),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const CircularProgressIndicator(),
            ..._results.map((user) => ListTile(
              title: Text(user['username']),
              subtitle: Text(user['email']),
              onTap: () => _startChat(user),
            )),
          ],
        ),
      ),
    );
  }
}