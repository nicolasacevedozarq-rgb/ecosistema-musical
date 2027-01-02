import 'dart:async';

/// Interfaz multiplataforma para el motor híbrido local de audio (Web Audio / Kotlin AudioTrack / Windows)
abstract class PlatformAudioBridge {
  Future<void> playFrequencies(
    List<double> frequencies, {
    int durationMs = 650,
    double gain = 0.35,
    String timbre = 'piano',
  });

  Future<void> startDrone(double frequencyHz, {double dbGain = -22.0});
  Future<void> stopDrone();
  Future<bool> downloadFile(String filename, String mimeType, String base64Data);
}
