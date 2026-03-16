import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../config/api_config.dart';

/// States for the Sarvam voice recording flow
enum SarvamVoiceState { idle, recording, processing }

/// Service to record audio and transcribe via Sarvam AI Saaras v3
class SarvamVoiceService {
  final AudioRecorder _recorder = AudioRecorder();
  SarvamVoiceState _state = SarvamVoiceState.idle;
  String? _recordingPath;

  SarvamVoiceState get state => _state;
  bool get isRecording => _state == SarvamVoiceState.recording;
  bool get isProcessing => _state == SarvamVoiceState.processing;

  /// Start recording audio to a temp file
  Future<bool> startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return false;

    final dir = await getTemporaryDirectory();
    _recordingPath = '${dir.path}/sarvam_input.wav';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: _recordingPath!,
    );

    _state = SarvamVoiceState.recording;
    return true;
  }

  /// Stop recording and send audio to Sarvam AI for transcription.
  /// Returns the transcribed text, or null on failure.
  Future<String?> stopAndTranscribe() async {
    if (_state != SarvamVoiceState.recording) return null;

    await _recorder.stop();
    _state = SarvamVoiceState.processing;

    try {
      final text = await _transcribeWithSarvam(_recordingPath!);
      _state = SarvamVoiceState.idle;
      return text;
    } catch (e) {
      _state = SarvamVoiceState.idle;
      return null;
    }
  }

  /// Cancel an active recording without transcribing
  Future<void> cancel() async {
    if (_state == SarvamVoiceState.recording) {
      await _recorder.cancel();
    }
    _state = SarvamVoiceState.idle;
  }

  Future<String?> _transcribeWithSarvam(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) return null;

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(ApiConfig.sarvamSttEndpoint),
    );

    request.headers['api-subscription-key'] = ApiConfig.sarvamApiKey;
    request.fields['model'] = 'saaras:v3';
    request.fields['language_code'] = ApiConfig.sarvamLanguageCode;
    request.files.add(
      await http.MultipartFile.fromPath('file', filePath),
    );

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      // Response: {"transcript": "recognized text"}
      final transcriptMatch = RegExp(r'"transcript"\s*:\s*"([^"]*)"').firstMatch(body);
      return transcriptMatch?.group(1);
    }

    return null;
  }

  void dispose() {
    _recorder.dispose();
  }
}
