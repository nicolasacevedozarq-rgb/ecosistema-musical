import 'package:flutter/services.dart';
import 'audio_platform_stub.dart';

/// Puente nativo Android (Kotlin AudioTrack / MidiManager) y Windows
class NativeAudioBridge implements PlatformAudioBridge {
  static const MethodChannel _channel = MethodChannel('com.ecosistemamusical/audio');

  @override
  Future<void> playFrequencies(
    List<double> frequencies, {
    int durationMs = 650,
    double gain = 0.35,
    String timbre = 'piano',
  }) async {
    try {
      await _channel.invokeMethod('playNotes', {
        'frequencies': frequencies,
        'durationMs': durationMs,
        'gain': gain,
        'timbre': timbre,
      });
    } on MissingPluginException {
      // Fallback silencioso en pruebas headless o desktop sin driver nativo
    } catch (_) {}
  }

  @override
  Future<void> startDrone(double frequencyHz, {double dbGain = -22.0}) async {
    try {
      await _channel.invokeMethod('startDrone', {
        'frequency': frequencyHz,
        'dbGain': dbGain,
      });
    } catch (_) {}
  }

  @override
  Future<void> stopDrone() async {
    try {
      await _channel.invokeMethod('stopDrone');
    } catch (_) {}
  }

  @override
  Future<bool> downloadFile(String filename, String mimeType, String base64Data) async {
    // En Android/Windows el exportador muestra el contenido listo para guardar o compartir
    return false;
  }
}

PlatformAudioBridge createPlatformAudioBridge() => NativeAudioBridge();
