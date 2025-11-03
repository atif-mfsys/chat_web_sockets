import 'dart:io';

import 'package:flutter/material.dart';
import 'package:web_sockets/message_model.dart';

class ChatBubble extends StatefulWidget {
  final MessageModel message;
  final void Function(String path) onPlayAudio;
  const ChatBubble(
      {super.key, required this.message, required this.onPlayAudio});

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool playing = false;

  @override
  Widget build(BuildContext context) {
    final msg = widget.message;
    return msg.isSender ? _buildSenderBubble(msg) : _buildReceiverBubble(msg);
  }

  Widget _buildSenderBubble(MessageModel msg) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFDCF8C6),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
            bottomLeft: Radius.circular(12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildInner(msg),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatTime(msg.timestamp),
                    style:
                        const TextStyle(fontSize: 10, color: Colors.black54)),
                const SizedBox(width: 4),
                _buildStatusIcon(msg.status),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiverBubble(MessageModel msg) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
            bottomRight: Radius.circular(12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: Offset(1, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInner(msg),
            const SizedBox(height: 4),
            Text(_formatTime(msg.timestamp),
                style: const TextStyle(fontSize: 10, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _buildInner(MessageModel msg) {
    switch (msg.type) {
      case MessageType.text:
        return Text(msg.content, style: const TextStyle(fontSize: 16));
      case MessageType.image:
        return msg.filePath != null && File(msg.filePath!).existsSync()
            ? Image.file(File(msg.filePath!),
                width: 200, height: 200, fit: BoxFit.cover)
            : const Icon(Icons.image);
      case MessageType.document:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file, size: 30, color: Colors.grey),
            const SizedBox(width: 8),
            Text(msg.content, overflow: TextOverflow.ellipsis),
          ],
        );
      case MessageType.audio:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
                size: 32,
              ),
              onPressed: () async {
                if (msg.filePath == null) return;
                setState(() => playing = !playing);
                widget.onPlayAudio(msg.filePath!);
                Future.delayed(const Duration(seconds: 10),
                    () => setState(() => playing = false));
              },
            ),
            const Text("Voice message"),
          ],
        );
    }
  }

  Widget _buildStatusIcon(MessageStatus status) {
    IconData icon;
    Color color = Colors.grey;
    switch (status) {
      case MessageStatus.sending:
        icon = Icons.access_time;
        break;
      case MessageStatus.sent:
        icon = Icons.check;
        break;
      case MessageStatus.delivered:
        icon = Icons.done_all;
        break;
      case MessageStatus.read:
        icon = Icons.done_all;
        color = Colors.blue;
        break;
    }
    return Icon(icon, size: 14, color: color);
  }

  String _formatTime(DateTime ts) =>
      '${ts.hour.toString().padLeft(2, '0')}:${ts.minute.toString().padLeft(2, '0')}';
}
