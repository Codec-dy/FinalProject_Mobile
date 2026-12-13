import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Util/api_service.dart';
import '../Util/user_data.dart';

class ChatboxScreen extends StatefulWidget {
  const ChatboxScreen({super.key});

  @override
  State<ChatboxScreen> createState() => _ChatboxScreenState();
}

class _ChatboxScreenState extends State<ChatboxScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isSending = false;

  static const _suggestions = [
    'What maintenance is coming up?',
    'Summarize my recent trips',
    'Explain my error codes',
    'How is my vehicle doing?',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? suggestion]) async {
    final question = (suggestion ?? _messageController.text).trim();
    if (question.isEmpty || _isSending) return;

    final vehicleId =
        context.read<UserData>().vehicleInfo?['id']?.toString();
    if (vehicleId == null || vehicleId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sign in and add a vehicle to use the vehicle assistant.'),
        ),
      );
      return;
    }

    setState(() {
      _messages.add(_ChatMessage(role: 'user', content: question));
      _isSending = true;
      if (suggestion == null) _messageController.clear();
    });
    _scrollToBottom();

    final response = await ApiService.sendData(
      dest: 'vehicle-chat',
      bodyJson: {
        'vehicle_id': vehicleId,
        'message': question,
        'history': _messages
            .take(_messages.length - 1)
            .toList()
            .reversed
            .take(12)
            .toList()
            .reversed
            .map((message) => message.toJson())
            .toList(),
      },
    );

    if (!mounted) return;
    setState(() {
      _isSending = false;
      final answer = response?['answer']?.toString().trim() ?? '';
      if (response?['success'] == true && answer.isNotEmpty) {
        _messages.add(_ChatMessage(role: 'assistant', content: answer));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not get a response. Check your connection and try again.',
            ),
          ),
        );
      }
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = context.watch<UserData>().vehicleInfo;
    final vehicleName = vehicle == null
        ? 'your vehicle'
        : [
            vehicle['year'],
            vehicle['make'],
            vehicle['model'],
          ].where((part) => part != null && part.toString().isNotEmpty).join(' ');

    return Scaffold(
      backgroundColor: const Color(0xFF061321),
      appBar: AppBar(
        title: const Text('Vehicle Assistant'),
        centerTitle: true,
        backgroundColor: const Color(0xFF071726),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? _buildWelcome(vehicleName)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                      itemCount: _messages.length + (_isSending ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= _messages.length) {
                          return const _TypingIndicator();
                        }
                        return _MessageBubble(message: _messages[index]);
                      },
                    ),
            ),
            _buildComposer(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome(String vehicleName) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.lightBlueAccent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.smart_toy_outlined,
            color: Colors.lightBlueAccent,
            size: 34,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Ask about your car',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'I can help with $vehicleName, recorded error codes, maintenance, '
          'recent trips, and available vehicle readings.',
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 15,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'TRY ASKING',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        for (final suggestion in _suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: _isSending ? null : () => _sendMessage(suggestion),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.13)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(suggestion),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildComposer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF071726),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              enabled: !_isSending,
              decoration: InputDecoration(
                hintText: 'Ask a question about your vehicle...',
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          IconButton.filled(
            onPressed: _isSending ? null : _sendMessage,
            tooltip: 'Send message',
            icon: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_upward_rounded),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.role, required this.content});

  final String role;
  final String content;

  Map<String, String> toJson() => {'role': role, 'content': content};
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF1769AA) : const Color(0xFF0A2034),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 5),
            bottomRight: Radius.circular(isUser ? 5 : 18),
          ),
          border: isUser
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Text(
          message.content,
          style: const TextStyle(fontSize: 14, height: 1.45),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Checking your vehicle data...', style: TextStyle(color: Colors.white60)),
          ],
        ),
      ),
    );
  }
}