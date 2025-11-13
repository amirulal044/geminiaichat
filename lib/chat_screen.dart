import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = []; // 👈 ubah jadi list of map
  bool _isLoading = false;

  Future<void> _sendMessage() async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": prompt});
      _isLoading = true;
      _controller.clear();
    });

    try {
      // 1️⃣ Ubah daftar pesan menjadi format JSON sesuai kebutuhan fungsi Supabase Edge
      final historyPayload = _messages.map((msg) {
        return {
          'role': msg['role'],
          'parts': [
            {'text': msg['text']},
          ],
        };
      }).toList();

      // 2️⃣ Kirim ke fungsi Edge (ask-gemini)
      final response = await Supabase.instance.client.functions.invoke(
        'ask-gemini',
        body: {'history': historyPayload},
      );

      // 3️⃣ Tangani respons
      final data = response.data;

      if (data == null) {
        throw Exception("Tidak ada data dari server.");
      }

      final aiResponse =
          data['response'] ?? data['error'] ?? "Tidak ada respons dari AI.";

      setState(() {
        _messages.add({"role": "model", "text": aiResponse});
      });
    } catch (error) {
      print("Error: $error");
      setState(() {
        _messages.add({
          "role": "error",
          "text": "⚠️ Terjadi kesalahan: $error",
        });
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 💬 Widget chat bubble
  Widget _buildMessage(Map<String, String> message) {
    final isUser = message['role'] == 'user';
    final isError = message['role'] == 'error';
    final text = message['text'] ?? '';

    Color bgColor;
    Alignment align;
    if (isUser) {
      bgColor = Colors.blueAccent.shade100;
      align = Alignment.centerRight;
    } else if (isError) {
      bgColor = Colors.red.shade100;
      align = Alignment.center;
    } else {
      bgColor = Colors.grey.shade200;
      align = Alignment.centerLeft;
    }

    return Align(
      alignment: align,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: const TextStyle(fontSize: 15)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("💬 Gemini Chat Sederhana")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessage(message);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: CircularProgressIndicator(),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !_isLoading,
                    decoration: const InputDecoration(
                      hintText: "Tanyakan sesuatu ke Gemini...",
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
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
