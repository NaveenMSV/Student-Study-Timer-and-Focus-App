import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  
  final List<Map<String, dynamic>> _messages = [
    {'role': 'ai', 'text': 'Hello! I am your Smart Study Assistant. How can I help you today?', 'type': 'text'}
  ];
  
  bool _isLoading = false;
  String _hintText = "Ask anything...";

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() {
      _messages.add({
        'role': 'user',
        'text': 'Attached an image',
        'type': 'image',
        'imagePath': image.path
      });
      _isLoading = true;
    });
    _scrollToBottom();

    // Simulate OCR and AI Analysis
    await Future.delayed(const Duration(seconds: 2));
    
    final response = "📄 **Summary**\nThis image contains notes about cellular biology.\n\n🔑 **Key Points**\n• Mitosis is cell division.\n• DNA replication happens in the S phase.\n• Checkpoints ensure healthy growth.";

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'text': response, 'type': 'text'});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  Future<void> _sendMessage({String? customText}) async {
    final text = customText ?? _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text, 'type': 'text'});
      _isLoading = true;
      _controller.clear();
      _hintText = "Ask anything...";
    });
    _scrollToBottom();

    // Smart Mock AI Response logic
    final response = await _getMockAIResponse(text);

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'text': response, 'type': 'text'});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  Future<String> _getMockAIResponse(String message) async {
    await Future.delayed(const Duration(seconds: 1)); // Typing animation delay
    
    final lowerMsg = message.toLowerCase();
    
    if (lowerMsg.contains('summarize')) {
      return "📄 **Summary**\nSummarizing effectively involves identifying the main idea and supporting details while omitting non-essential information.";
    }
    
    if (lowerMsg.contains('explain')) {
      return "💡 **Explanation**\nTo explain a topic, I break it down into simple terms, use analogies, and focus on the 'Why' behind the 'What'.";
    }

    if (lowerMsg.contains('newton')) {
      return "🍎 **Newton's Laws**\n1. Objects stay at rest/motion unless forced.\n2. F = ma.\n3. Every action has an equal/opposite reaction.";
    } 
    
    if (lowerMsg.contains('study') || lowerMsg.contains('tips')) {
      return "📚 **Study Tips**\n• Pomodoro: 25m focus, 5m break.\n• Active Recall: Test yourself instead of re-reading.\n• Spaced Repetition: Review over increasing intervals.";
    } 
    
    if (lowerMsg.contains('motivation') || lowerMsg.contains('focus')) {
      return "🔥 **Keep Going!**\nSmall progress every day adds up to big results. Focus on the process, not just the outcome. You've got this!";
    }

    return "I can help explain concepts, summarize notes, or provide study tips. Try using the quick actions above or asking something specific!";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A5AE0),
        title: const Text("Smart Assistant ✨"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildQuickActions(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _ChatBubble(msg: msg);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text("AI is typing...", style: TextStyle(color: Colors.black38, fontStyle: FontStyle.italic)),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _actionChip("Explain Topic", Icons.lightbulb_outline, "Enter topic to explain"),
          _actionChip("Summarize", Icons.summarize_outlined, "Enter topic to summarize"),
          _actionChip("Study Tips", Icons.auto_stories_outlined, "Give me study tips"),
          _actionChip("Motivation", Icons.bolt, "Give me motivation"),
        ],
      ),
    );
  }

  Widget _actionChip(String label, IconData icon, String hint) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: const Color(0xFF6A5AE0)),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        onPressed: () {
          setState(() => _hintText = hint);
          if (label == "Study Tips" || label == "Motivation") {
            _sendMessage(customText: label);
          }
        },
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add_a_photo_outlined, color: Color(0xFF6A5AE0)),
              onPressed: _pickImage,
            ),
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: _hintText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  fillColor: Colors.grey[100],
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFF6A5AE0),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: () => _sendMessage(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final Map<String, dynamic> msg;

  const _ChatBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final bool isAI = msg['role'] == 'ai';
    final bool isImage = msg['type'] == 'image';

    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isAI ? Colors.white : const Color(0xFF6A5AE0),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isAI ? 0 : 16),
            bottomRight: Radius.circular(isAI ? 16 : 0),
          ),
          boxShadow: [
            if (isAI) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
          ],
        ),
        child: isImage 
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(msg['imagePath']), height: 150, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 8),
                const Text("Uploaded an image", style: TextStyle(color: Colors.white, fontSize: 13, fontStyle: FontStyle.italic)),
              ],
            )
          : Text(
              msg['text']!,
              style: TextStyle(
                color: isAI ? Colors.black87 : Colors.white,
                fontSize: 15,
                height: 1.4,
              ),
            ),
      ),
    );
  }
}
