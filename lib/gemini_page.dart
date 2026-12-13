import 'package:material_ui/material_ui.dart';

import 'services/gemini_service.dart';

class GeminiPage extends StatefulWidget {
  final GeminiService? geminiService;

  const GeminiPage({super.key, this.geminiService});

  @override
  State<GeminiPage> createState() => _GeminiPageState();
}

class _GeminiPageState extends State<GeminiPage> {
  final TextEditingController _questionController = TextEditingController();

  late final GeminiService _geminiService =
      widget.geminiService ?? GeminiService();

  String _answer = '';
  bool _isLoading = false;

  Future<void> _askGemini() async {
    final question = _questionController.text.trim();

    if (question.isEmpty || _isLoading) return;

    setState(() {
      _isLoading = true;
      _answer = '';
    });

    try {
      final answer = await _geminiService.askQuestion(question);

      if (!mounted) return;

      setState(() {
        _answer = answer;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _answer = 'Unable to get an answer: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gemini AI Assistant'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ask Gemini',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Ask a question and get an AI-generated answer.'),
            const SizedBox(height: 20),
            TextField(
              controller: _questionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Your question',
                hintText:
                    'Example: What should I consider when booking a hotel?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Try asking:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  [
                    'What facilities should I look for in a hotel?',
                    'What should I consider before booking?',
                    'How do I choose a suitable hotel?',
                  ].map((question) {
                    return ActionChip(
                      label: Text(question),
                      onPressed: () {
                        setState(() {
                          _questionController.text = question;
                        });
                      },
                    );
                  }).toList(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isLoading ? null : _askGemini,
              child: Text(_isLoading ? 'Generating...' : 'Ask Gemini'),
            ),
            const SizedBox(height: 24),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_answer.isNotEmpty) ...[
              const Text(
                'Gemini Response',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_answer),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
