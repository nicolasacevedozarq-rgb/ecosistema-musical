import 'dart:async';
import '../music/music_theory.dart';
import 'audio_platform_stub.dart';
import 'audio_platform_native.dart' if (dart.library.js_interop) 'audio_platform_web.dart';

/// Motor Híbrido Local de Audio con selector 12-TET / 5-Limit JI / 7-Limit JI
class LocalAudioEngine {
  final PlatformAudioBridge _bridge = createPlatformAudioBridge();
  bool _droneActive = false;

  bool get isDroneActive => _droneActive;

  Future<void> playMidiNotes(
    List<int> midiNotes, {
    required int tonicPitchClass,
    required TuningSystem tuning,
    int durationMs = 700,
    double gain = 0.35,
    String timbre = 'piano',
  }) async {
    final freqs = midiNotes
        .map((m) => MusicTheory.midiToFrequency(
              m,
              tonicPitchClass: tonicPitchClass,
              tuning: tuning,
            ))
        .toList();
    await _bridge.playFrequencies(freqs, durationMs: durationMs, gain: gain, timbre: timbre);
  }

  Future<void> playRawFrequencies(
    List<double> freqs, {
    int durationMs = 850,
    double gain = 0.32,
    String timbre = 'pure',
  }) async {
    await _bridge.playFrequencies(freqs, durationMs: durationMs, gain: gain, timbre: timbre);
  }

  /// Cadencia preparatoria Sound before Sight (I - IV - V - I) en la tonalidad activa
  Future<void> playPreparatoryCadence({
    required int tonicPitchClass,
    required TuningSystem tuning,
  }) async {
    final root = 48 + tonicPitchClass;
    final chords = [
      [root, root + 4, root + 7, root + 12], // I
      [root + 5, root + 9, root + 12, root + 17], // IV
      [root + 7, root + 11, root + 14, root + 17], // V7
      [root, root + 4, root + 7, root + 12], // I
    ];
    for (int i = 0; i < chords.length; i++) {
      await playMidiNotes(
        chords[i],
        tonicPitchClass: tonicPitchClass,
        tuning: tuning,
        durationMs: i == 3 ? 950 : 480,
      );
      await Future<void>.delayed(Duration(milliseconds: i == 3 ? 650 : 440));
    }
  }

  /// Reproduce una secuencia de notas/escala en arpegio o línea melódica
  Future<void> playSequence(
    List<int> midiNotes, {
    required int tonicPitchClass,
    required TuningSystem tuning,
    int stepMs = 260,
    String timbre = 'piano',
  }) async {
    for (final m in midiNotes) {
      await playMidiNotes(
        [m],
        tonicPitchClass: tonicPitchClass,
        tuning: tuning,
        durationMs: (stepMs * 1.4).round(),
        timbre: timbre,
      );
      await Future<void>.delayed(Duration(milliseconds: stepMs));
    }
  }

  /// Drone tonal continuo calibrado a -22 dB
  Future<void> toggleDrone({
    required int tonicPitchClass,
    required TuningSystem tuning,
    double dbGain = -22.0,
  }) async {
    if (_droneActive) {
      await stopDrone();
    } else {
      await startDrone(tonicPitchClass: tonicPitchClass, tuning: tuning, dbGain: dbGain);
    }
  }

  Future<void> startDrone({
    required int tonicPitchClass,
    required TuningSystem tuning,
    double dbGain = -22.0,
  }) async {
    final freq = MusicTheory.midiToFrequency(
      48 + tonicPitchClass, // Octava 3 (ej. Do3 = 130.81 Hz)
      tonicPitchClass: tonicPitchClass,
      tuning: tuning,
    );
    _droneActive = true;
    await _bridge.startDrone(freq, dbGain: dbGain);
  }

  Future<void> stopDrone() async {
    _droneActive = false;
    await _bridge.stopDrone();
  }

  Future<void> playMetronomeClick({bool accent = false}) async {
    await _bridge.playFrequencies(
      [accent ? 1320.0 : 880.0],
      durationMs: 75,
      gain: accent ? 0.36 : 0.22,
      timbre: 'click',
    );
  }

  Future<bool> downloadFile(String filename, String mimeType, String base64Data) {
    return _bridge.downloadFile(filename, mimeType, base64Data);
  }
}
