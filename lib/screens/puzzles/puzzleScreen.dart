import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({super.key});

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  final _answerController = TextEditingController();
  late int _a, _b, _answer;
  String? _result;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _generatePuzzle();
  }

  void _generatePuzzle() {
    final rand = Random();
    _a = rand.nextInt(20) + 1;
    _b = rand.nextInt(20) + 1;
    _answer = _a + _b;
    _answerController.clear();
    setState(() { _result = null; _solved = false; });
  }

  Future<void> _checkAnswer() async {
    final input = int.tryParse(_answerController.text.trim());
    if (input == null) return;

    if (input == _answer) {
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid);
      final userDoc = await userRef.get();
      final currentCoins = userDoc.data()?['coins'] ?? 0;
      await userRef.update({'coins': currentCoins + 1500});
      setState(() { _result = 'Correct! +1500 coins 🎉'; _solved = true; });
    } else {
      setState(() { _result = 'Wrong, try again!'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Solve Puzzle')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Solve this:', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            Text('$_a + $_b = ?', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            TextField(
              controller: _answerController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Your answer', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            if (_result != null)
              Text(_result!, style: TextStyle(
                fontSize: 18,
                color: _solved ? Colors.green : Colors.red,
              )),
            const SizedBox(height: 16),
            if (!_solved)
              ElevatedButton(onPressed: _checkAnswer, child: const Text('Submit'))
            else
              ElevatedButton(onPressed: _generatePuzzle, child: const Text('Next Puzzle')),
          ],
        ),
      ),
    );
  }
}