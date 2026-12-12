import 'package:flutter/material.dart';

import 'services/ai_service.dart';

enum AiStatus { empty, loading, success, error }

class AiConciergePage extends StatefulWidget {
  const AiConciergePage({super.key, required this.service});

  final AiService service;

  @override
  State<AiConciergePage> createState() => _AiConciergePageState();
}

class _AiConciergePageState extends State<AiConciergePage> {
  final _prompt = TextEditingController();
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';
  String _asked = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _prompt.text.trim();
    if (question.isEmpty) {
      _fail('Type a question first.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _asked = question;
      _status = AiStatus.loading;
    });
    try {
      final answer = await withBackoff(() => widget.service.ask(question));
      if (!mounted) return;
      setState(() {
        _answer = answer;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loading = _status == AiStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Ask the Concierge')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _prompt,
            enabled: !loading,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Your question',
              hintText: 'e.g. What can I do near UNIMAS in the evening?',
              prefixIcon: const Icon(Icons.auto_awesome),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: loading ? null : _ask,
            icon: const Icon(Icons.send),
            label: Text(loading ? 'Asking...' : 'Ask'),
          ),
          const SizedBox(height: 24),
          _body(context),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (_status) {
      AiStatus.empty => const Text(
        'Ask the Gemini concierge anything about your stay.',
        textAlign: TextAlign.center,
      ),
      AiStatus.loading => const Center(child: CircularProgressIndicator()),
      AiStatus.success => Card(
        child: ListTile(
          leading: const Icon(Icons.support_agent),
          title: Text('Q: $_asked'),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_answer),
          ),
        ),
      ),
      AiStatus.error => Column(
        children: [
          Text(_error, style: TextStyle(color: scheme.error)),
          TextButton(onPressed: _ask, child: const Text('Try again')),
        ],
      ),
    };
  }
}
