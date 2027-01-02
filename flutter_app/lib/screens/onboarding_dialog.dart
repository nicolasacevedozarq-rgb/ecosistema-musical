import 'package:material_ui/material_ui.dart';
import '../core/music/music_theory.dart';
import '../core/state/app_controller.dart';

class OnboardingDiagnosticDialog extends StatefulWidget {
  final EcosystemController controller;
  const OnboardingDiagnosticDialog({super.key, required this.controller});

  @override
  State<OnboardingDiagnosticDialog> createState() => _OnboardingDiagnosticDialogState();
}

class _OnboardingDiagnosticDialogState extends State<OnboardingDiagnosticDialog> {
  late TextEditingController _nameCtrl;
  String _instrument = 'guitar';
  String _vocalRange = 'C3 – G3';
  double _earScore = 0.50;
  double _motorScore = 0.50;
  double _theoryScore = 0.35;
  TuningSystem _tuning = TuningSystem.tet12;
  bool _earSampleHeard = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.controller.displayName);
    _instrument = widget.controller.primaryInstrument;
    _vocalRange = widget.controller.vocalRangeLabel;
    _earScore = widget.controller.diagnosticEarScore;
    _motorScore = widget.controller.diagnosticMotorScore;
    _theoryScore = widget.controller.diagnosticTheoryScore;
    _tuning = widget.controller.tuningSystem;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCCFBF1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.hearing_rounded, color: Color(0xFF0F766E)),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Onboarding Diagnóstico — Sound before Sight',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          'Separamos tu percepción auditiva, coordinación motora y teoría para calibrar la zona bayesiana (75%–80%).',
                          style: TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tu nombre o perfil musical',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Instrumento primario (todas las capas siguen disponibles)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _instChip('guitar', 'Guitarra (CAGED + Tab)', Icons.music_note_rounded),
                  _instChip('piano', 'Piano (Gran Pentagrama)', Icons.piano_rounded),
                  _instChip('voice', 'Canto (Drone + Cents)', Icons.mic_rounded),
                  _instChip('integral', 'Integral (Guitarra+Piano+Canto)', Icons.hub_rounded),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF99F6E4)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Prueba Auditiva Rápida (Cadencia I–IV–V–I)',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F766E))),
                          Text(
                            _earSampleHeard
                                ? 'Cadencia reproducida. Ajusta abajo tu nivel percibido de oído interno.'
                                : 'Escucha primero la cadencia preparatoria antes de calibrar tu perfil.',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: () {
                        widget.controller.audio.playPreparatoryCadence(
                          tonicPitchClass: 0,
                          tuning: _tuning,
                        );
                        setState(() => _earSampleHeard = true);
                      },
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Escuchar'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sliderRow('1. Percepción auditiva (oído relativo / centro tonal)', _earScore,
                  (v) => setState(() => _earScore = v)),
              _sliderRow('2. Coordinación motora (instrumento / afinación vocal)', _motorScore,
                  (v) => setState(() => _motorScore = v)),
              _sliderRow('3. Lectura y armonía funcional (armaduras, II–V–I)', _theoryScore,
                  (v) => setState(() => _theoryScore = v)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _vocalRange,
                      decoration: const InputDecoration(
                        labelText: 'Rango vocal inicial',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'C3 – G3', child: Text('C3 – G3 (Grave / Barítono)')),
                        DropdownMenuItem(value: 'A3 – E4', child: Text('A3 – E4 (Medio / Agudo)')),
                      ],
                      onChanged: (v) => setState(() => _vocalRange = v ?? 'C3 – G3'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<TuningSystem>(
                      initialValue: _tuning,
                      decoration: const InputDecoration(
                        labelText: 'Sistema de afinación',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: TuningSystem.values
                          .map((t) => DropdownMenuItem(value: t, child: Text(t.code)))
                          .toList(),
                      onChanged: (v) => setState(() => _tuning = v ?? TuningSystem.tet12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Explorar primero'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: () {
                      widget.controller.completeOnboarding(
                        name: _nameCtrl.text,
                        instrument: _instrument,
                        vocalRange: _vocalRange,
                        earScore: _earScore,
                        motorScore: _motorScore,
                        theoryScore: _theoryScore,
                        tuning: _tuning,
                      );
                      Navigator.of(context).pop();
                    },
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                    icon: const Icon(Icons.check_circle_rounded),
                    label: const Text('Calibrar Grafo Bayesiano'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _instChip(String value, String label, IconData icon) {
    final selected = _instrument == value;
    return ChoiceChip(
      selected: selected,
      avatar: Icon(icon, size: 16, color: selected ? Colors.white : const Color(0xFF0F766E)),
      label: Text(label),
      selectedColor: const Color(0xFF0F766E),
      labelStyle: TextStyle(color: selected ? Colors.white : const Color(0xFF0F172A), fontWeight: FontWeight.w600),
      onSelected: (_) => setState(() => _instrument = value),
    );
  }

  Widget _sliderRow(String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            Text('${(value * 100).round()}%',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0F766E))),
          ],
        ),
        Slider(
          value: value,
          min: 0.15,
          max: 0.90,
          activeColor: const Color(0xFF0F766E),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
