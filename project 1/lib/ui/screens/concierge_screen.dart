import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microfit_app/core/providers/app_state.dart';
import 'package:microfit_app/core/ai/workout_concierge.dart';

class ConciergeScreen extends StatefulWidget {
  const ConciergeScreen({super.key});

  @override
  State<ConciergeScreen> createState() => _ConciergeScreenState();
}

class _ConciergeScreenState extends State<ConciergeScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_ChatMessage>[];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addBotMessage(
        'Hey there! 👋 I\'m your AI Workout Concierge.\n\n'
        'Tell me what you need:\n'
        '• "I have 2 minutes for core"\n'
        '• "I feel sore, give me stretches"\n'
        '• "Something intense for 5 minutes"\n'
        '• "Upper body workout"',
        suggestions: ['2 min core', 'I feel sore', '5 min intense'],
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addBotMessage(String text, {List<String>? suggestions}) {
    setState(() => _messages.add(_ChatMessage(text: text, isUser: false, suggestions: suggestions)));
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _addUserMessage(String text) {
    setState(() => _messages.add(_ChatMessage(text: text, isUser: true)));
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    _addUserMessage(text);
    _controller.clear();

    final state = context.read<AppState>();
    setState(() => _isLoading = true);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final response = state.processConciergeMessage(text);

      String reply = response.message;
      if (response.hasWorkout) {
        final w = response.generatedWorkout!;
        reply += '\n\n${w.title}\n${w.durationMinutes} min · ${w.difficulty} · ${w.category}\n${w.caloriesBurned} cal · ${w.experienceReward} XP';
      }

      _addBotMessage(reply, suggestions: response.suggestions.isNotEmpty ? response.suggestions : null);
      setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.smart_toy, color: Color(0xFF9C27B0), size: 24),
            SizedBox(width: 8),
            Text('AI Workout Concierge'),
          ],
        ),
        backgroundColor: const Color(0xFF16213e),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildMessageBubble(msg);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF9C27B0)),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF16213e),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Tell me what you need...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      filled: true,
                      fillColor: const Color(0xFF1a1a2e),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _sendMessage(_controller.text),
                  child: Container(
                    width: 48, height: 48,
                    decoration: const BoxDecoration(
                      color: Color(0xFF9C27B0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage msg) {
    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8, left: 40),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
            ),
            borderRadius: BorderRadius.circular(20).copyWith(bottomRight: Radius.zero),
          ),
          child: Text(msg.text, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32, height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF9C27B0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.smart_toy, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16213e),
                    borderRadius: BorderRadius.circular(20).copyWith(bottomLeft: Radius.zero),
                  ),
                  child: Text(msg.text, style: const TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ),
            ],
          ),
          if (msg.suggestions != null && msg.suggestions!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 40, bottom: 12),
              child: Wrap(
                spacing: 8, runSpacing: 8,
                children: msg.suggestions!.map((s) => GestureDetector(
                  onTap: () => _sendMessage(s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16213e),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF9C27B0).withOpacity(0.5)),
                    ),
                    child: Text(s, style: const TextStyle(color: Color(0xFF9C27B0), fontSize: 13)),
                  ),
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final List<String>? suggestions;

  _ChatMessage({required this.text, required this.isUser, this.suggestions});
}
