import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/curriculum/curriculum_data.dart';
import '../core/state/app_controller.dart';

/// Cabina Vocal, Metrónomo Tap Tempo y Diagnóstico Automático en Cents (Arquitectura Fase 2)
class VocalBoothScreen extends StatefulWidget {
  final EcosystemController controller;
  const VocalBoothScreen({super.key, required this.controller});

  @override
  State<VocalBoothScreen> createState() => _VocalBoothScreenState();
}

class _VocalBoothScreenState extends State<VocalBoothScreen> {
  int _selectedDrillIndex = 0;
  double _simulatedCents = -6.0;
  double _simulatedStartCents = -6.0;
  double _simulatedEndCents = -4.0;
  bool _octaveEquivalent = false;

  // Metrónomo con Tap Tempo + Contraste Binario/Ternario
  int _bpm = 96;
  int _beatsPerMeasure = 4; // 4=4/4 binario, 6=6/8 ternario compuesto
  int _currentBeat = 0;
  Timer? _metroTimer;
  DateTime? _lastTap;

  @override
  void dispose() {
    _metroTimer?.cancel();
    super.dispose();
  }

  void _toggleMetronome() {
    if (_metroTimer != null) {
      _metroTimer?.cancel();
      _metroTimer = null;
      setState(() => _currentBeat = 0);
      return;
    }
    final ms = (60000 / _bpm).round().clamp(200, 1500);
    _metroTimer = Timer.periodic(Duration(milliseconds: ms), (_) {
      final accent = _currentBeat == 0 || (_beatsPerMeasure == 6 && _currentBeat == 3);
      widget.controller.audio.playMetronomeClick(accent: accent);
      setState(() => _currentBeat = (_currentBeat + 1) % _beatsPerMeasure);
    });
  }

  void _handleTapTempo() {
    final now = DateTime.now();
    if (_lastTap != null) {
      final diffMs = now.difference(_lastTap!).inMilliseconds;
      if (diffMs > 250 && diffMs < 2000) {
        setState(() => _bpm = (60000 / diffMs).round().clamp(40, 220));
      }
    }
    _lastTap = now;
    widget.controller.audio.playMetronomeClick(accent: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final drill = CurriculumData.vocalDrills[_selectedDrillIndex];
    final diagnosis = c.diagnoseVocalDeviation(
      avgCents: _simulatedCents,
      startCents: _simulatedStartCents,
      endCents: _simulatedEndCents,
      isOctaveEquivalent: _octaveEquivalent,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera de Cabina Vocal
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.mic_rounded, color: Color(0xFF5EEAD4), size: 28),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cabina Vocal y Entrenamiento de Oído (Rutina 10 min • Tolerancia 50c / 25c)',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        Text(
                          'Rango inicial: ${c.vocalRangeLabel} • Tonalidad activa: ${c.activeKeyName} • Pipeline YIN 7 pasos listo',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: c.toggleDrone,
                  style: FilledButton.styleFrom(
                    backgroundColor: c.audio.isDroneActive ? const Color(0xFFD97706) : const Color(0xFF0F766E),
                  ),
                  icon: Icon(c.audio.isDroneActive ? Icons.stop_rounded : Icons.graphic_eq_rounded),
                  label: Text(c.audio.isDroneActive ? 'Detener Drone -22 dB' : 'Activar Drone -22 dB (D)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final drillsCard = Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Los 5 Drills Diarios sobre Drone',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    const SizedBox(height: 10),
                    ...List.generate(CurriculumData.vocalDrills.length, (i) {
                      final d = CurriculumData.vocalDrills[i];
                      final selected = i == _selectedDrillIndex;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: selected ? const Color(0xFFF0FDFA) : const Color(0xFFF8FAFC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: selected ? const Color(0xFF0F766E) : const Color(0xFFE2E8F0),
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            title: Text('${i + 1}. ${d.name} — ${d.subtitleEs}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            subtitle: Text(d.instructionEs, style: const TextStyle(fontSize: 11.5)),
                            trailing: IconButton(
                              tooltip: 'Escuchar patrón guía',
                              icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF0F766E)),
                              onPressed: () {
                                final shifted = d.targetMidiPattern.map((m) => m + c.activeTonicPitchClass).toList();
                                c.audio.playSequence(
                                  shifted,
                                  tonicPitchClass: c.activeTonicPitchClass,
                                  tuning: c.tuningSystem,
                                  stepMs: 420,
                                  timbre: 'pure',
                                );
                              },
                            ),
                            onTap: () => setState(() => _selectedDrillIndex = i),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );

              final tunerDiagCard = Column(
                children: [
                  // Afinador Visual + Simulador de Diagnóstico Automático en Cents
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('Diagnóstico Vocal Automático (Cents)',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                            const Spacer(),
                            Chip(
                              backgroundColor: diagnosis.isPrecise
                                  ? const Color(0xFFDCFCE7)
                                  : diagnosis.isPass
                                      ? const Color(0xFFFEF3C7)
                                      : const Color(0xFFFEE2E2),
                              label: Text(
                                '${diagnosis.centsDeviation >= 0 ? "+" : ""}${diagnosis.centsDeviation.toStringAsFixed(0)} cents',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Barra visual de afinación (-60c .. 0 .. +60c) con banda verde ±25c y ámbar ±50c
                        _buildCentsMeter(_simulatedCents),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: diagnosis.isPrecise ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: diagnosis.isPrecise ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(diagnosis.labelEs,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                              const SizedBox(height: 4),
                              Text(diagnosis.correctionEs, style: const TextStyle(fontSize: 12.5)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text('Probar perfiles acústicos del clasificador automático:',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _presetBtn('Preciso (-6c)', -6, -6, -4, false),
                            _presetBtn('Flat (-38c)', -38, -32, -44, false),
                            _presetBtn('Sharp (+36c)', 36, 30, 42, false),
                            _presetBtn('Scooping', -14, -48, -4, false),
                            _presetBtn('Deriva', -18, -5, -42, false),
                            _presetBtn('Octava Equiv.', -10, -10, -8, true),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Drill activo: ${drill.name} → corrige: ${drill.targetedIssue}',
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Metrónomo Tap Tempo + Contraste Binario/Ternario (T3)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timer_rounded, color: Color(0xFF7C3AED), size: 18),
                            const SizedBox(width: 6),
                            const Text('Metrónomo Tap Tempo y Métrica Binaria/Ternaria',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                            const Spacer(),
                            Text('$_bpm BPM',
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF7C3AED))),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            FilledButton.icon(
                              onPressed: _toggleMetronome,
                              style: FilledButton.styleFrom(
                                backgroundColor: _metroTimer != null ? const Color(0xFFDC2626) : const Color(0xFF7C3AED),
                              ),
                              icon: Icon(_metroTimer != null ? Icons.stop_rounded : Icons.play_arrow_rounded),
                              label: Text(_metroTimer != null ? 'Parar' : 'Iniciar'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: _handleTapTempo,
                              icon: const Icon(Icons.touch_app_rounded, size: 16),
                              label: const Text('Tap Tempo'),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              selected: _beatsPerMeasure == 4,
                              label: const Text('4/4 Binario'),
                              onSelected: (_) => setState(() => _beatsPerMeasure = 4),
                            ),
                            const SizedBox(width: 6),
                            ChoiceChip(
                              selected: _beatsPerMeasure == 6,
                              label: const Text('6/8 Ternario'),
                              onSelected: (_) => setState(() => _beatsPerMeasure = 6),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: List.generate(_beatsPerMeasure, (b) {
                            final active = _metroTimer != null && b == _currentBeat;
                            final strong = b == 0 || (_beatsPerMeasure == 6 && b == 3);
                            return Expanded(
                              child: Container(
                                height: 14,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  color: active
                                      ? (strong ? const Color(0xFF7C3AED) : const Color(0xFF38BDF8))
                                      : const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: drillsCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: tunerDiagCard),
                  ],
                );
              }
              return Column(children: [drillsCard, const SizedBox(height: 16), tunerDiagCard]);
            },
          ),
        ],
      ),
    );
  }

  Widget _presetBtn(String label, double avg, double start, double end, bool oct) {
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _simulatedCents = avg;
          _simulatedStartCents = start;
          _simulatedEndCents = end;
          _octaveEquivalent = oct;
        });
      },
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
      child: Text(label, style: const TextStyle(fontSize: 11.5)),
    );
  }

  Widget _buildCentsMeter(double cents) {
    final normalized = ((cents.clamp(-60.0, 60.0) + 60.0) / 120.0);
    return Column(
      children: [
        SizedBox(
          height: 30,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  // Zona acierto ±50c
                  Container(
                    width: w * (100 / 120),
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  // Zona precisa ±25c
                  Container(
                    width: w * (50 / 120),
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF86EFAC),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  // Centro 0 cents
                  Container(width: 2, height: 22, color: const Color(0xFF0F766E)),
                  // Aguja actual
                  Positioned(
                    left: (normalized * w - 7).clamp(0.0, w - 14),
                    child: Container(
                      width: 14,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('-60c (Flat)', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            Text('±25c Preciso', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF0F766E))),
            Text('+60c (Sharp)', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
          ],
        ),
      ],
    );
  }
}
