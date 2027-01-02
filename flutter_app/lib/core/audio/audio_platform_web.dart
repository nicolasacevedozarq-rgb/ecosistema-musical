import 'dart:convert';
import 'dart:js_interop';
import 'audio_platform_stub.dart';

@JS('EcosistemaAudio.playNotes')
external void _jsPlayNotes(JSString freqsJson, JSNumber durationMs, JSNumber gain, JSString timbre);

@JS('EcosistemaAudio.startDrone')
external void _jsStartDrone(JSNumber freq, JSNumber dbGain);

@JS('EcosistemaAudio.stopDrone')
external void _jsStopDrone();

@JS('EcosistemaAudio.downloadFile')
external JSBoolean _jsDownloadFile(JSString filename, JSString mimeType, JSString base64Data);

class WebAudioBridge implements PlatformAudioBridge {
  @override
  Future<void> playFrequencies(
    List<double> frequencies, {
    int durationMs = 650,
    double gain = 0.35,
    String timbre = 'piano',
  }) async {
    try {
      _jsPlayNotes(
        jsonEncode(frequencies).toJS,
        durationMs.toJS,
        gain.toJS,
        timbre.toJS,
      );
    } catch (_) {}
  }

  @override
  Future<void> startDrone(double frequencyHz, {double dbGain = -22.0}) async {
    try {
      _jsStartDrone(frequencyHz.toJS, dbGain.toJS);
    } catch (_) {}
  }

  @override
  Future<void> stopDrone() async {
    try {
      _jsStopDrone();
    } catch (_) {}
  }

  @override
  Future<bool> downloadFile(String filename, String mimeType, String base64Data) async {
    try {
      return _jsDownloadFile(filename.toJS, mimeType.toJS, base64Data.toJS).toDart;
    } catch (_) {
      return false;
    }
  }
}

PlatformAudioBridge createPlatformAudioBridge() => WebAudioBridge();
