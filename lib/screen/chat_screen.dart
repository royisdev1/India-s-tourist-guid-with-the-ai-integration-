import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:link_preview_generator/link_preview_generator.dart';
import '../services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final GeminiService _geminiService = GeminiService();
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages =
      []; // {role: user/ai, text: message}
  bool _isLoading = false;

  /// Normalize links: fix goo.gl/app.goo.gl -> maps, strip junk params, force https
  String _normalizeLink(String url) {
    try {
      final uri = Uri.parse(url);

      // Fix goo.gl or Firebase dynamic link pointing to Maps
      if (uri.host.contains("goo.gl") || uri.host.contains("app.goo.gl")) {
        return "https://maps.google.com"; // fallback
      }

      // Clean tracking params
      return Uri(scheme: "https", host: uri.host, path: uri.path).toString();
    } catch (_) {
      return url;
    }
  }

  Future<void> _openLink(String url) async {
    final fixedUrl = _normalizeLink(url);
    final uri = Uri.parse(fixedUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open $fixedUrl')));
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": text});
      _isLoading = true;
    });
    _controller.clear();

    try {
      final reply = await _geminiService.sendMessage(text);
      setState(() {
        _messages.add({"role": "ai", "text": reply});
      });
    } catch (e) {
      setState(() {
        _messages.add({"role": "ai", "text": "⚠️ Error: $e"});
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  Widget _buildMessageBubble(Map<String, String> msg) {
    final isUser = msg["role"] == "user";
    final text = msg["text"] ?? "";

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF791118) : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: isUser
            ? Text(text, style: const TextStyle(color: Colors.white))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Linkify(
                    text: text,
                    style: const TextStyle(color: Colors.black87),
                    linkStyle: const TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                    onOpen: (link) => _openLink(link.url),
                  ),
                  const SizedBox(height: 6),
                  if (text.contains("http")) // add preview only for links
                    LinkPreviewGenerator(
                      link: _normalizeLink(text),
                      showDomain: true,
                      bodyMaxLines: 2,
                      borderRadius: 12,
                      backgroundColor: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Chat Helper'),
        backgroundColor: const Color(0xFF800000),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) =>
                  _buildMessageBubble(_messages[index]),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Explore the India...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.deepPurple),
                  onPressed: _isLoading ? null : _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
