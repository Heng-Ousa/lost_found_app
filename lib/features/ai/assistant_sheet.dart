import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'ai_api.dart';
import 'listing_detail.dart';

class AssistantSheet extends StatefulWidget {
  const AssistantSheet({super.key});
  @override
  State<AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends State<AssistantSheet> {
  final _input = TextEditingController();
  final _api = AiApi();
  final _turns = <Json>[];
  final _cancel = CancelToken();
  bool _sending = false;
  String? _error;

  Future<void> _send() async {
    final message = _input.text.trim();
    if (_sending || message.isEmpty) return;
    final history = _turns.reversed
        .take(6)
        .toList()
        .reversed
        .map(
          (t) => {
            'role': t['role'],
            'content': (t['content'] as String).characters.take(950).toString(),
          },
        )
        .toList();
    setState(() {
      _error = null;
      _sending = true;
      _turns.add({'role': 'user', 'content': message});
    });
    _input.clear();
    try {
      final reply = await _api.chat(message, history, _cancel);
      if (mounted) {
        setState(
          () => _turns.add({
            'role': 'assistant',
            'content': reply['answer'],
            'ids': reply['itemIds'],
          }),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _turns.removeLast();
          _input.text = message;
          _error = aiError(e);
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _open(String id) async {
    try {
      final listing = await _api.listing(id);
      if (mounted) showListing(context, listing);
    } catch (e) {
      if (mounted) setState(() => _error = aiError(e));
    }
  }

  @override
  void dispose() {
    _cancel.cancel();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: FractionallySizedBox(
          heightFactor: .76,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Lost & Found assistant',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Close assistant',
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Expanded(
                  child: _turns.isEmpty
                      ? const Center(
                          child: Text(
                            'Describe what you lost, or ask how to file a report.',
                          ),
                        )
                      : ListView.builder(
                          reverse: true,
                          itemCount: _turns.length,
                          itemBuilder: (_, index) {
                            final turn = _turns[_turns.length - 1 - index];
                            final mine = turn['role'] == 'user';
                            return Align(
                              alignment: mine
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.all(12),
                                constraints: const BoxConstraints(
                                  maxWidth: 310,
                                ),
                                decoration: BoxDecoration(
                                  color: mine
                                      ? theme.colorScheme.primaryContainer
                                      : theme
                                            .colorScheme
                                            .surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SelectableText(turn['content']),
                                    for (final id
                                        in (turn['ids'] as List? ?? []).indexed)
                                      TextButton(
                                        onPressed: () => _open(id.$2),
                                        child: Text(
                                          'View listing ${id.$1 + 1}',
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                if (_sending) const LinearProgressIndicator(),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                TextField(
                  controller: _input,
                  enabled: !_sending,
                  maxLength: 1000,
                  onSubmitted: (_) => _send(),
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Ask a question',
                    suffixIcon: IconButton(
                      tooltip: 'Send',
                      icon: const Icon(Icons.arrow_upward),
                      onPressed: _sending ? null : _send,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
