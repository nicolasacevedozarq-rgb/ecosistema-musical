import 'package:material_ui/material_ui.dart';
import '../core/music/music_theory.dart';

/// Teclado interactivo sincronizado (Piano Complementario y enlaces de voces)
class PianoKeyboardWidget extends StatelessWidget {
  final int startMidi;
  final int endMidi;
  final List<int> highlightedMidi;
  final int tonicPitchClass;
  final bool preferFlats;
  final bool showSolfege;
  final ValueChanged<int> onKeyPressed;

  const PianoKeyboardWidget({
    super.key,
    this.startMidi = 48, // C3
    this.endMidi = 76, // E5
    required this.highlightedMidi,
    required this.tonicPitchClass,
    this.preferFlats = false,
    this.showSolfege = true,
    required this.onKeyPressed,
  });

  static bool _isBlack(int midi) {
    const blackPcs = {1, 3, 6, 8, 10};
    return blackPcs.contains(midi % 12);
  }

  @override
  Widget build(BuildContext context) {
    final whiteKeys = <int>[];
    for (int m = startMidi; m <= endMidi; m++) {
      if (!_isBlack(m)) whiteKeys.add(m);
    }

    final activeSet = highlightedMidi.toSet();
    final activePitchClasses = highlightedMidi.map((m) => m % 12).toSet();

    return SizedBox(
      height: 152,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final whiteWidth = constraints.maxWidth / whiteKeys.length;
          final blackWidth = whiteWidth * 0.64;

          final blackWidgets = <Widget>[];
          for (int i = 0; i < whiteKeys.length; i++) {
            final wMidi = whiteKeys[i];
            final candidateBlack = wMidi + 1;
            if (candidateBlack <= endMidi && _isBlack(candidateBlack)) {
              final isExact = activeSet.contains(candidateBlack);
              final isPcMatch = activePitchClasses.contains(candidateBlack % 12);
              final isRoot = (candidateBlack % 12) == tonicPitchClass;
              final left = (i + 1) * whiteWidth - blackWidth / 2;

              blackWidgets.add(
                Positioned(
                  left: left,
                  top: 0,
                  width: blackWidth,
                  height: 92,
                  child: GestureDetector(
                    onTap: () => onKeyPressed(candidateBlack),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      decoration: BoxDecoration(
                        color: isExact
                            ? (isRoot ? const Color(0xFF0F766E) : const Color(0xFF0284C7))
                            : isPcMatch
                                ? const Color(0xFF1E3A5F)
                                : const Color(0xFF0F172A),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
                        border: Border.all(color: Colors.black87, width: 1),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 2)),
                        ],
                      ),
                      alignment: Alignment.bottomCenter,
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        MusicTheory.noteName(candidateBlack, preferFlats: preferFlats, includeOctave: false),
                        style: TextStyle(
                          color: isExact ? Colors.white : Colors.white60,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
          }

          return Stack(
            children: [
              Row(
                children: whiteKeys.map((midi) {
                  final isExact = activeSet.contains(midi);
                  final isPcMatch = activePitchClasses.contains(midi % 12);
                  final isRoot = (midi % 12) == tonicPitchClass;
                  final isMiddleC = midi == 60;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onKeyPressed(midi),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        margin: const EdgeInsets.symmetric(horizontal: 0.5),
                        decoration: BoxDecoration(
                          color: isExact
                              ? (isRoot ? const Color(0xFF99F6E4) : const Color(0xFFBAE6FD))
                              : isPcMatch
                                  ? const Color(0xFFF0FDFA)
                                  : Colors.white,
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
                          border: Border.all(
                            color: isExact ? const Color(0xFF0F766E) : const Color(0xFFCBD5E1),
                            width: isExact ? 1.8 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (isExact)
                              Container(
                                width: 10,
                                height: 10,
                                margin: const EdgeInsets.only(bottom: 4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isRoot ? const Color(0xFF0F766E) : const Color(0xFF0284C7),
                                ),
                              ),
                            if (showSolfege && isExact)
                              Text(
                                MusicTheory.solfegeSyllable(midi, tonicPitchClass),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F766E),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                isMiddleC
                                    ? 'C4'
                                    : MusicTheory.noteName(midi, preferFlats: preferFlats, includeOctave: false),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isMiddleC || isExact ? FontWeight.w800 : FontWeight.w500,
                                  color: isMiddleC ? const Color(0xFFD97706) : const Color(0xFF334155),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              ...blackWidgets,
            ],
          );
        },
      ),
    );
  }
}
