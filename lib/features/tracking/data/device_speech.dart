import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart';

class DeviceSpeechService {
  DeviceSpeechService([SpeechToText? speech])
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  Future<String?> listenForFood() async {
    final ready = await _speech.initialize();
    if (!ready) return null;
    final result = Completer<String?>();
    var words = '';
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 12),
        pauseFor: const Duration(seconds: 3),
      ),
      onResult: (value) {
        words = value.recognizedWords.trim();
        if (value.finalResult && !result.isCompleted) result.complete(words);
      },
    );
    final value = await result.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () => words,
    );
    await _speech.stop();
    return value == null || value.isEmpty ? null : value;
  }
}
