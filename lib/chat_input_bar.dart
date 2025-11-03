import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/public/flutter_sound_recorder.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:web_sockets/chat_bubble.dart';
import 'package:web_sockets/main.dart';
import 'package:web_sockets/message_model.dart';
import 'package:web_sockets/services/websocket_service.dart';
import 'package:path/path.dart' as p;

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<MessageModel> _messages = [];
  late WebSocketService _ws;
  StreamSubscription<Map<String, dynamic>>? _wsSub;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String myId = 'device_1'; // give device_2 another id

  @override
  void initState() {
    super.initState();
    _ws = WebSocketService(WS_URL);
    _ws.connect();

    _wsSub = _ws.incomingController.stream.listen((json) {
      if (json['senderId'] == myId) return; // ignore my own
      final incoming = MessageModel.fromJson(json, incoming: true);
      setState(() => _messages.add(incoming));
    });
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    _ws.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _sendMessage(MessageModel msg) {
    setState(() => _messages.add(msg));
    final envelope = {
      'envelope': 'message',
      'payload': {...msg.toJson(), 'senderId': myId},
    };
    _ws.sendJson(envelope);
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => msg.status = MessageStatus.sent);
    });
  }

  Future<void> _playAudio(String path) async {
    if (File(path).existsSync()) {
      await _audioPlayer.play(DeviceFileSource(path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        title: Row(
          children: [
            const CircleAvatar(child: Icon(Icons.person)),
            const SizedBox(width: 8),
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('John Doe', style: TextStyle(fontSize: 16)),
                  Text('online', style: TextStyle(fontSize: 12)),
                ]),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemBuilder: (context, i) {
                final msg = _messages[i];
                return ChatBubble(
                  message: msg,
                  onPlayAudio: (path) => _playAudio(path),
                );
              },
            ),
          ),
          ChatInputBar(
            onSend: _sendMessage,
            onPickImage: _sendMessage,
            onPickDocument: _sendMessage,
            onSendAudio: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class ChatInputBar extends StatefulWidget {
  final Function(MessageModel) onSend;
  final Function(MessageModel) onPickImage;
  final Function(MessageModel) onPickDocument;
  final Function(MessageModel) onSendAudio;

  const ChatInputBar({
    super.key,
    required this.onSend,
    required this.onPickImage,
    required this.onPickDocument,
    required this.onSendAudio,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _isRecording = false;
  String? _currentRecordPath;

  @override
  void initState() {
    super.initState();
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    await Permission.microphone.request();
    await _recorder.openRecorder();
  }

  @override
  void dispose() {
    _controller.dispose();
    _recorder.closeRecorder();
    super.dispose();
  }

  Future<void> _sendText() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final m = MessageModel(
      id: DateTime.now().toIso8601String(),
      content: text,
      type: MessageType.text,
      isSender: true,
      timestamp: DateTime.now(),
    );
    widget.onSend(m);
    _controller.clear();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      final m = MessageModel(
        id: DateTime.now().toIso8601String(),
        content: 'Image',
        type: MessageType.image,
        isSender: true,
        timestamp: DateTime.now(),
        filePath: picked.path,
      );
      widget.onPickImage(m);
    }
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      final pth = result.files.single.path!;
      final m = MessageModel(
        id: DateTime.now().toIso8601String(),
        content: p.basename(pth),
        type: MessageType.document,
        isSender: true,
        timestamp: DateTime.now(),
        filePath: pth,
      );
      widget.onPickDocument(m);
    }
  }

  Future<void> _startRecording() async {
    final path = await MediaUtils.getTempAudioPath();
    await _recorder.startRecorder(toFile: path);
    setState(() {
      _isRecording = true;
      _currentRecordPath = path;
    });
  }

  Future<void> _stopRecordingAndSend() async {
    await _recorder.stopRecorder();
    setState(() => _isRecording = false);
    if (_currentRecordPath != null) {
      final m = MessageModel(
        id: DateTime.now().toIso8601String(),
        content: 'Voice message',
        type: MessageType.audio,
        isSender: true,
        timestamp: DateTime.now(),
        filePath: _currentRecordPath!,
      );
      widget.onSendAudio(m);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          IconButton(
              icon: const Icon(Icons.attach_file), onPressed: _pickDocument),
          IconButton(
              icon: const Icon(Icons.camera_alt),
              onPressed: () => _pickImage(ImageSource.camera)),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Message',
                border: InputBorder.none,
              ),
              minLines: 1,
              maxLines: 5,
            ),
          ),
          GestureDetector(
            onLongPressStart: (_) => _startRecording(),
            onLongPressEnd: (_) => _stopRecordingAndSend(),
            child: CircleAvatar(
              backgroundColor: _isRecording ? Colors.red : Colors.green,
              child: Icon(_isRecording ? Icons.mic : Icons.mic_none,
                  color: Colors.white),
            ),
          ),
          IconButton(icon: const Icon(Icons.send), onPressed: _sendText),
        ],
      ),
    );
  }
}
