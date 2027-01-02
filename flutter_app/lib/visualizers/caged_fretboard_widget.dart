import 'package:material_ui/material_ui.dart';
import '../core/music/music_theory.dart';

/// Mástil de Guitarra CAGED interactivo:
/// 7 pasos relacionales: cuerdas al aire E-A-D-G-B-E, trastes guía 3-5-7-9-12,
/// zonas 0-5 / 5-9 / 9-12 y 5 formas móviles CAGED sincronizadas con audio.
class CagedFretboardWidget extends StatelessWidget {
  final int tonicPitchClass;
  final List<int> activeMidiNotes;
  final String cagedShape; // C, A, G, E, D
  final String fretZone; // all, 0-5, 5-9, 9-12
  final bool preferFlats;
  final ValueChanged<int> onFretTapped;

  const CagedFretboardWidget({
    super.key,
    required this.tonicPitchClass,
    required this.activeMidiNotes,
    required this.cagedShape,
    required this.fretZone,
    this.preferFlats = false,
    required this.onFretTapped,
  });

  static const int fretCount = 13; // 0..12
  static const List<int> landmarkFrets = [3, 5, 7, 9, 12];
  static const List<String> stringLabels = ['1ª E', '2ª B', '3ª G', '4ª D', '5ª A', '6ª E'];

  @override
  Widget build(BuildContext context) {
    final activePcs = activeMidiNotes.map((m) => m % 12).toSet();
    final (cagedMin, cagedMax) = MusicTheory.cagedFretWindow(tonicPitchClass, cagedShape);
    final (zoneMin, zoneMax) = switch (fretZone) {
      '0-5' => (0, 5),
      '5-9' => (5, 9),
      '9-12' => (9, 12),
      _ => (0, 12),
    };

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Column(
        children: [
          // Encabezado con números de trastes y Landmarks 3-5-7-9-12
          Row(
            children: [
              const SizedBox(width: 40),
              ...List.generate(fretCount, (fret) {
                final isLandmark = landmarkFrets.contains(fret);
                final inCaged = fret >= cagedMin && fret <= cagedMax;
                return Expanded(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: inCaged
                            ? const Color(0xFF0F766E).withValues(alpha: 0.45)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        fret == 0 ? '0' : '$fret',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isLandmark ? FontWeight.w800 : FontWeight.w500,
                          color: isLandmark ? const Color(0xFFFBBF24) : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 6),
          // 6 Cuerdas interactivas
          ...List.generate(6, (sIdx) {
            final openMidi = MusicTheory.guitarOpenStringsHighToLow[sIdx];
            final stringThickness = 1.1 + sIdx * 0.35;

            return SizedBox(
              height: 27,
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    child: Text(
                      stringLabels[sIdx],
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ...List.generate(fretCount, (fret) {
                    final midi = openMidi + fret;
                    final pc = midi % 12;
                    final isActive = activePcs.contains(pc);
                    final isRoot = pc == tonicPitchClass;
                    final inZone = fret >= zoneMin && fret <= zoneMax;
                    final inCaged = fret >= cagedMin && fret <= cagedMax;
                    final isVisible = isActive && inZone;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onFretTapped(midi),
                        child: Container(
                          decoration: BoxDecoration(
                            color: inCaged
                                ? const Color(0xFF0F766E).withValues(alpha: 0.18)
                                : (fret == 0 ? const Color(0xFF0F172A) : Colors.transparent),
                            border: Border(
                              right: BorderSide(
                                color: fret == 0 ? const Color(0xFFF8FAFC) : const Color(0xFF475569),
                                width: fret == 0 ? 3.0 : 1.0,
                              ),
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Cuerda metálica
                              Container(
                                height: stringThickness,
                                color: const Color(0xFF94A3B8).withValues(alpha: 0.7),
                              ),
                              // Marcador de nota activa
                              if (isVisible)
                                Container(
                                  width: 21,
                                  height: 21,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isRoot
                                        ? const Color(0xFF14B8A6)
                                        : inCaged
                                            ? const Color(0xFF38BDF8)
                                            : const Color(0xFF475569),
                                    border: Border.all(
                                      color: isRoot ? Colors.white : Colors.white54,
                                      width: isRoot ? 1.6 : 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    MusicTheory.noteName(midi, preferFlats: preferFlats, includeOctave: false),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),
          // Leyenda ergonómica de trastes guía y forma CAGED
          Wrap(
            spacing: 12,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Forma CAGED "$cagedShape": trastes $cagedMin–$cagedMax • Regla traste 5 (3ª→2ª = traste 4)',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5),
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LegendDot(color: Color(0xFF14B8A6), label: 'Tónica'),
                  SizedBox(width: 8),
                  _LegendDot(color: Color(0xFF38BDF8), label: 'Forma CAGED'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10)),
      ],
    );
  }
}
