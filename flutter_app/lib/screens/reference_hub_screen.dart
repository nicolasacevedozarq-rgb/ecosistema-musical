import 'package:material_ui/material_ui.dart';
import '../core/music/music_theory.dart';
import '../core/state/app_controller.dart';
import '../visualizers/caged_fretboard_widget.dart';
import '../visualizers/circle_of_fifths_widget.dart';
import '../visualizers/piano_keyboard_widget.dart';
import '../visualizers/staff_notation_widget.dart';

/// Centro de Consulta Profesional y 4 Visualizadores Vectoriales Sincronizados:
/// 1) Círculo de Quintas (12 tonos + 3 enarmonías)
/// 2) Gran Pentagrama + Tablatura Híbrida + Look Ahead
/// 3) Teclado Interactivo (Piano Complementario)
/// 4) Mástil Guitarra CAGED (zonas 0-5 / 5-9 / 9-12 y 5 formas móviles)
class ReferenceHubScreen extends StatefulWidget {
  final EcosystemController controller;
  const ReferenceHubScreen({super.key, required this.controller});

  @override
  State<ReferenceHubScreen> createState() => _ReferenceHubScreenState();
}

class _ReferenceHubScreenState extends State<ReferenceHubScreen> {
  int _capoFret = 2;
  int _intervalNumber = 3;
  String _intervalQuality = 'Mayor';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final diatonicChords = MusicTheory.diatonicSeventhChords(
      c.activeTonicPitchClass,
      preferFlats: c.preferFlats,
    );
    final thirdCentsDiff = MusicTheory.centsDifferenceFrom12Tet(4, c.tuningSystem);
    final seventhCentsDiff = MusicTheory.centsDifferenceFrom12Tet(10, c.tuningSystem);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Barra superior de afinación 12-TET / 5-Limit JI / 7-Limit JI y utilidades
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Sistema de Afinación:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                SegmentedButton<TuningSystem>(
                  segments: TuningSystem.values
                      .map((t) => ButtonSegment(value: t, label: Text(t.code, style: const TextStyle(fontSize: 12))))
                      .toList(),
                  selected: {c.tuningSystem},
                  onSelectionChanged: (s) => c.setTuningSystem(s.first),
                ),
                Chip(
                  backgroundColor: const Color(0xFFF0FDFA),
                  label: Text(
                    '3ªM: ${thirdCentsDiff.toStringAsFixed(1)}c • 7ªm: ${seventhCentsDiff.toStringAsFixed(1)}c vs 12-TET',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: c.toggleEnharmonicPreference,
                  icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                  label: Text(c.preferFlats ? 'Enarmonía: ♭ (Dob/Solb/Reb)' : 'Enarmonía: ♯ (Si/Fa#/Do#)'),
                ),
                FilledButton.icon(
                  onPressed: () => c.audio.playPreparatoryCadence(
                    tonicPitchClass: c.activeTonicPitchClass,
                    tuning: c.tuningSystem,
                  ),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text('Cadencia I–IV–V–I (${c.activeKeyName})'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Split-screen Tablet: Izquierda Círculo de Quintas + Buscadores | Derecha Pentagrama + Piano + Mástil CAGED
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 960;
              final leftColumn = Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text('Círculo de Quintas Interactivo',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${c.activeKeyName} / ${c.activeRelativeMinorName}',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F766E)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 310),
                          child: CircleOfFifthsWidget(
                            selectedIndex: c.selectedCircleIndex,
                            preferFlats: c.preferFlats,
                            onKeySelected: (idx) => c.selectCircleKey(idx),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Calculadora de Cejilla + Inversión Relámpago (9 - n)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Calculadora de Cejilla y Transportador',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text('Capo traste $_capoFret:', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                            Expanded(
                              child: Slider(
                                value: _capoFret.toDouble(),
                                min: 0,
                                max: 9,
                                divisions: 9,
                                activeColor: const Color(0xFF0F766E),
                                onChanged: (v) => setState(() => _capoFret = v.round()),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Para sonar en ${c.activeKeyName} con cejilla en traste $_capoFret → toca forma de ${MusicTheory.capoChordShape(c.activeTonicPitchClass, _capoFret, preferFlats: c.preferFlats)}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
                        ),
                        const Divider(height: 22),
                        const Text('Cálculo Relámpago de Inversiones (9 - n)',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            DropdownButton<int>(
                              value: _intervalNumber,
                              items: [2, 3, 4, 5, 6, 7]
                                  .map((n) => DropdownMenuItem(value: n, child: Text('$n.ª')))
                                  .toList(),
                              onChanged: (v) => setState(() => _intervalNumber = v ?? 3),
                            ),
                            DropdownButton<String>(
                              value: _intervalQuality,
                              items: const ['Mayor', 'menor', 'Justa', 'Aumentada', 'Disminuida']
                                  .map((q) => DropdownMenuItem(value: q, child: Text(q)))
                                  .toList(),
                              onChanged: (v) => setState(() => _intervalQuality = v ?? 'Mayor'),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDFA),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Invierte a: ${MusicTheory.invertInterval(_intervalNumber, _intervalQuality)}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFF0F766E)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final rightColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Acordes Cuatríadas Diatónicos de la tonalidad seleccionada
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '7 Cuatríadas Diatónicas de ${c.activeKeyName} (T / S / D)',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                            DropdownButton<String>(
                              value: c.selectedScaleName,
                              isDense: true,
                              items: MusicTheory.scaleIntervals.keys
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12))))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) c.selectScale(v);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: diatonicChords.map((ch) {
                            final funcColor = ch.functionTag == 'T'
                                ? const Color(0xFF0F766E)
                                : ch.functionTag == 'S'
                                    ? const Color(0xFF0284C7)
                                    : const Color(0xFFD97706);
                            return ActionChip(
                              backgroundColor: funcColor.withValues(alpha: 0.10),
                              side: BorderSide(color: funcColor.withValues(alpha: 0.45)),
                              label: Text(
                                '${ch.roman}: ${ch.symbol} [${ch.functionTag}]',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: funcColor),
                              ),
                              onPressed: () => c.setCustomActiveNotes(
                                ch.midiNotes,
                                '${ch.symbol} (${ch.roman} • Escala: ${ch.recommendedScale})',
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Visualizador 1: Gran Pentagrama + Tablatura Híbrida + Look Ahead + 7 Claves
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Clave:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                      DropdownButton<ClefType>(
                        value: c.selectedClef,
                        isDense: true,
                        items: ClefType.values
                            .map((cl) => DropdownMenuItem(value: cl, child: Text(cl.labelEs, style: const TextStyle(fontSize: 12))))
                            .toList(),
                        onChanged: (cl) {
                          if (cl != null) c.setClef(cl);
                        },
                      ),
                      FilterChip(
                        selected: c.lookAheadHideActiveMeasure,
                        label: const Text('Entrenar Look Ahead (ocultar compás)', style: TextStyle(fontSize: 11.5)),
                        onSelected: (_) => c.toggleLookAheadMask(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  StaffNotationWidget(
                    midiNotes: c.activeMidiNotes,
                    activeClef: c.selectedClef,
                    tonicPitchClass: c.activeTonicPitchClass,
                    preferFlats: c.preferFlats,
                    lookAheadMaskActive: c.lookAheadHideActiveMeasure,
                    title: c.activeSelectionLabel,
                  ),
                  const SizedBox(height: 12),
                  // Visualizador 2: Teclado Interactivo (Piano Complementario)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Icon(Icons.piano_rounded, size: 16, color: Color(0xFF0F766E)),
                            const Text('Teclado Sincronizado (Do Móvil + C4)',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                            TextButton.icon(
                              onPressed: () => c.audio.playMidiNotes(
                                c.activeMidiNotes,
                                tonicPitchClass: c.activeTonicPitchClass,
                                tuning: c.tuningSystem,
                              ),
                              icon: const Icon(Icons.volume_up_rounded, size: 16),
                              label: const Text('Tocar Bloque'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        PianoKeyboardWidget(
                          highlightedMidi: c.activeMidiNotes,
                          tonicPitchClass: c.activeTonicPitchClass,
                          preferFlats: c.preferFlats,
                          onKeyPressed: (midi) {
                            c.audio.playMidiNotes(
                              [midi],
                              tonicPitchClass: c.activeTonicPitchClass,
                              tuning: c.tuningSystem,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Visualizador 3: Mástil de Guitarra CAGED
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Forma CAGED:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                      ...['C', 'A', 'G', 'E', 'D'].map((shape) => ChoiceChip(
                            selected: c.selectedCagedShape == shape,
                            label: Text(shape, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5)),
                            selectedColor: const Color(0xFF0F766E),
                            labelStyle: TextStyle(
                                color: c.selectedCagedShape == shape ? Colors.white : const Color(0xFF0F172A)),
                            onSelected: (_) => c.setCagedShape(shape),
                          )),
                      DropdownButton<String>(
                        value: c.selectedFretZone,
                        isDense: true,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('Zona: Todo el mástil', style: TextStyle(fontSize: 12))),
                          DropdownMenuItem(value: '0-5', child: Text('Zona 0–5', style: TextStyle(fontSize: 12))),
                          DropdownMenuItem(value: '5-9', child: Text('Zona 5–9', style: TextStyle(fontSize: 12))),
                          DropdownMenuItem(value: '9-12', child: Text('Zona 9–12', style: TextStyle(fontSize: 12))),
                        ],
                        onChanged: (v) {
                          if (v != null) c.setFretZone(v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  CagedFretboardWidget(
                    tonicPitchClass: c.activeTonicPitchClass,
                    activeMidiNotes: c.activeMidiNotes,
                    cagedShape: c.selectedCagedShape,
                    fretZone: c.selectedFretZone,
                    preferFlats: c.preferFlats,
                    onFretTapped: (midi) {
                      c.audio.playMidiNotes(
                        [midi],
                        tonicPitchClass: c.activeTonicPitchClass,
                        tuning: c.tuningSystem,
                        timbre: 'guitar',
                      );
                    },
                  ),
                ],
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 340, child: leftColumn),
                    const SizedBox(width: 18),
                    Expanded(child: rightColumn),
                  ],
                );
              }
              return Column(children: [leftColumn, const SizedBox(height: 16), rightColumn]);
            },
          ),
        ],
      ),
    );
  }
}
