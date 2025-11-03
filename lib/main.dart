import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path/path.dart' as p;
import 'package:web_sockets/chat_input_bar.dart';

/// Replace with your WebSocket URL
const String WS_URL =
    'wss://s15414.nyc1.piesocket.com/v3/1?api_key=1yrj6Xk1Bjaovzqc2Y6Smz64ToXdB8rEj1BTFnAI&notify_self=1';

void main() {
  runApp(const WhatsAppStyleApp());
}

class WhatsAppStyleApp extends StatelessWidget {
  const WhatsAppStyleApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WhatsApp Style Chat (WebSocket)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home:  ChatScreen(),
    );
  }
}

/// Message Type


/// WebSocket Service


/// Utils for audio
class MediaUtils {
  static Future<String> getTempAudioPath() async {
    final dir = await getTemporaryDirectory();
    return p.join(
        dir.path, 'audio_${DateTime.now().millisecondsSinceEpoch}.aac');
  }
}



/// ChatBubble Widget

/// Chat Input Bar

