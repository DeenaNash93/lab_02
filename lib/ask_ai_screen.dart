import 'package:flutter/material.dart';
import 'ai_service.dart';

class AskAiScreen extends StatefulWidget {
  const AskAiScreen({super.key});
  @override
  State<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends State<AskAiScreen> {
  final _ai = AiService();
  final _controller = TextEditingController();
  Future<String>? _answerFuture;   // null until the first question

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _answerFuture = _ai.ask(prompt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask AI')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Ask a question...',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: _send, child: const Text('Send')),
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: _answerFuture == null
                ? const Center(child: Text('The answer will appear here.'))
                : FutureBuilder<String>(
                    future: _answerFuture,
                    builder: (context, snapshot) {
                      // 1. Waiting
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      // 2. Error
                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Error: ${snapshot.error}',
                              textAlign: TextAlign.center),
                        );
                      }
                      // 3. Answer
                      return SingleChildScrollView(
                        child: SelectableText(snapshot.data!),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
