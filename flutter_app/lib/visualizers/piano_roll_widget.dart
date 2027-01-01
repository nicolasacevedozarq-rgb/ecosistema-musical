import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/audio/audio_engine.dart';
import '../core/music/music_theory.dart';
import '../core/music/musicxml_midi.dart';

/// Piano Roll interactivo + Simulador de Serie Armónica (T0) con exportación MIDI/MusicXML
class PianoRollWidget extends StatefulWidget {
  final LocalAudioEngine audio;
  final int tonicPitchClass;
  final TuningSystem tuning;
  final int bpm;
  final ValueChanged<List<ScoreNoteEvent>>? onExportMusicXml;
  final ValueChanged<List<ScoreNoteEvent>>? onExportMidi;

  const PianoRollWidget({
    super.key,
    required this.audio,
    required this.tonicPitchClass,
    required this.tuning,
    required this.bpm,
    this.onExportMusicXml,
    this.onExportMidi,
  });

  @override
  State<PianoRollWidget> createState() => _PianoRollWidgetState();
}

class _PianoRollWidgetState extends State<PianoRollWidget> {
  // 8 filas (escala diatónica + tónica superior) x 8 pasos (corcheas/negras)
  static const int steps = 8;
  late List<List<bool>> grid;
  int currentStep = -1;
  Timer? _timer;

  List<int> get rowMidiNotes {
    final scale = MusicTheory.buildScaleMidi(widget.tonicPitchClass, 'Mayor (Jónica)', baseOctaveMidi: 60);
    return scale.reversed.toList();
  }

  @override
  void initState() {
    super.initState();
    // Patrón inicial arpegiado II–V–I musical
    grid = List.generate(8, (r) => List.generate(steps, (c) => false));
    grid[7][0] = true; // Do
    grid[5][1] = true; // Mi
    grid[3][2] = true; // Sol
    grid[1][3] = true; // Si
    grid[0][4] = true; // Do5
    grid[2][5] = true; // La
    grid[3][6] = true; // Sol
    grid[5][7] = true; // Mi
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<ScoreNoteEvent> _buildEvents() {
    final notes = rowMidiNotes;
    final events = <ScoreNoteEvent>[];
    for (int col = 0; col < steps; col++) {
      for (int row = 0; row < notes.length; row++) {
        if (grid[row][col]) {
          events.add(ScoreNoteEvent(midi: notes[row], startBeat: col * 0.5, durationBeats: 0.5));
        }
      }
    }
    return events;
  }

  void _togglePlay() {
    if (_timer != null) {
      _timer?.cancel();
      _timer = null;
      setState(() => currentStep = -1);
      return;
    }
    final stepMs = ((60000 / widget.bpm) / 2).round().clamp(120, 600);
    _timer = Timer.periodic(Duration(milliseconds: stepMs), (_) {
      final next = (currentStep + 1) % steps;
      setState(() => currentStep = next);
      final notes = rowMidiNotes;
      final active = <int>[];
      for (int r = 0; r < notes.length; r++) {
        if (grid[r][next]) active.add(notes[r]);
      }
      if (active.isNotEmpty) {
        widget.audio.playMidiNotes(
          active,
          tonicPitchClass: widget.tonicPitchClass,
          tuning: widget.tuning,
          durationMs: (stepMs * 1.35).round(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notes = rowMidiNotes;
    final playing = _timer != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.piano_rounded, color: Color(0xFF5EEAD4), size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Piano Roll Interactivo (Laboratorio de Composición)',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
              FilledButton.icon(
                onPressed: _togglePlay,
                style: FilledButton.styleFrom(
                  backgroundColor: playing ? const Color(0xFFDC2626) : const Color(0xFF0F766E),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                icon: Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 18),
                label: Text(playing ? 'Detener' : 'Reproducir'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => widget.onExportMusicXml?.call(_buildEvents()),
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF5EEAD4)),
                icon: const Icon(Icons.code_rounded, size: 16),
                label: const Text('MusicXML'),
              ),
              const SizedBox(width: 6),
              OutlinedButton.icon(
                onPressed: () => widget.onExportMidi?.call(_buildEvents()),
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFFBBF24)),
                icon: const Icon(Icons.download_rounded, size: 16),
                label: const Text('MIDI'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(notes.length, (r) {
            final midi = notes[r];
            return Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(
                      '${MusicTheory.noteName(midi)} (${MusicTheory.solfegeSyllable(midi, widget.tonicPitchClass)})',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                  ),
                  ...List.generate(steps, (c) {
                    final active = grid[r][c];
                    final isPlayhead = c == currentStep;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => grid[r][c] = !grid[r][c]);
                          if (grid[r][c]) {
                            widget.audio.playMidiNotes(
                              [midi],
                              tonicPitchClass: widget.tonicPitchClass,
                              tuning: widget.tuning,
                              durationMs: 350,
                            );
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 90),
                          height: 22,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            color: active
                                ? (isPlayhead ? const Color(0xFFFBBF24) : const Color(0xFF14B8A6))
                                : (isPlayhead ? const Color(0xFF334155) : const Color(0xFF1E293B)),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: c % 2 == 0 ? const Color(0xFF334155) : const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Simulador de Serie Armónica (Territorio T0: parciales 1..12 sobre fundamental Do2 = 65.41 Hz)
class HarmonicSeriesSimulatorWidget extends StatefulWidget {
  final LocalAudioEngine audio;
  const HarmonicSeriesSimulatorWidget({super.key, required this.audio});

  @override
  State<HarmonicSeriesSimulatorWidget> createState() => _HarmonicSeriesSimulatorWidgetState();
}

class _HarmonicSeriesSimulatorWidgetState extends State<HarmonicSeriesSimulatorWidget> {
  final Set<int> enabledPartials = {1, 2, 3, 5};
  static const double fundamentalHz = 65.406; // Do2 (basado en La4=440 Hz)

  static const List<String> partialLabels = [
    '1: Do2 (Fund)',
    '2: Do3 (8ª)',
    '3: Sol3 (5ªJ)',
    '4: Do4 (8ª)',
    '5: Mi4 (3ªM -14c)',
    '6: Sol4 (5ªJ)',
    '7: Sib4 (7ª -31c)',
    '8: Do5 (8ª)',
  ];

  void _audition() {
    final freqs = enabledPartials.map((p) => fundamentalHz * p).toList();
    if (freqs.isNotEmpty) {
      widget.audio.playRawFrequencies(freqs, durationMs: 1100, gain: 0.34, timbre: 'pure');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.waves_rounded, color: Color(0xFF0F766E), size: 18),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'T0 — Simulador de Serie Armónica (La=440 Hz • Fundamental Do2 = 65.4 Hz)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFF0F172A)),
                ),
              ),
              FilledButton.icon(
                onPressed: _audition,
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                icon: const Icon(Icons.volume_up_rounded, size: 16),
                label: const Text('Escuchar Espectro'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 76,
            width: double.infinity,
            child: CustomPaint(
              painter: _HarmonicWavePainter(partials: enabledPartials),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(partialLabels.length, (i) {
              final n = i + 1;
              final active = enabledPartials.contains(n);
              return FilterChip(
                selected: active,
                label: Text(partialLabels[i], style: const TextStyle(fontSize: 11)),
                selectedColor: const Color(0xFFCCFBF1),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      enabledPartials.add(n);
                    } else if (enabledPartials.length > 1) {
                      enabledPartials.remove(n);
                    }
                  });
                  _audition();
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _HarmonicWavePainter extends CustomPainter {
  final Set<int> partials;
  _HarmonicWavePainter({required this.partials});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFF8FAFC);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)), bg);

    final midY = size.height / 2;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY),
        Paint()..color = const Color(0xFFCBD5E1)..strokeWidth = 1);

    final path = Path();
    const samples = 240;
    for (int i = 0; i <= samples; i++) {
      final t = (i / samples) * 2 * math.pi * 2;
      double yVal = 0;
      double norm = 0;
      for (final p in partials) {
        final amp = 1.0 / math.pow(p, 0.7);
        yVal += math.sin(p * t) * amp;
        norm += amp;
      }
      final x = (i / samples) * size.width;
      final y = midY - (yVal / math.max(1.0, norm)) * (size.height * 0.42);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF0F766E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _HarmonicWavePainter old) => old.partials.length != partials.length;
}
