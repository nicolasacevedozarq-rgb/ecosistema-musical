import 'package:material_ui/material_ui.dart';
import '../core/music/music_theory.dart';

/// Gran Pentagrama (Sol + Fa conectados por Do central) + Tablatura Híbrida + Modo Look Ahead
class StaffNotationWidget extends StatelessWidget {
  final List<int> midiNotes;
  final ClefType activeClef;
  final int tonicPitchClass;
  final bool preferFlats;
  final bool lookAheadMaskActive;
  final String title;

  const StaffNotationWidget({
    super.key,
    required this.midiNotes,
    required this.activeClef,
    required this.tonicPitchClass,
    this.preferFlats = false,
    this.lookAheadMaskActive = false,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.music_note_rounded, size: 16, color: Color(0xFF0F766E)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$title • ${activeClef.labelEs}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFF0F172A)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (lookAheadMaskActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Look Ahead: Compás 1 oculto',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF92400E)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 158,
            width: double.infinity,
            child: CustomPaint(
              painter: _GrandStaffHybridTabPainter(
                midiNotes: midiNotes,
                activeClef: activeClef,
                tonicPitchClass: tonicPitchClass,
                preferFlats: preferFlats,
                lookAheadMaskActive: lookAheadMaskActive,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GrandStaffHybridTabPainter extends CustomPainter {
  final List<int> midiNotes;
  final ClefType activeClef;
  final int tonicPitchClass;
  final bool preferFlats;
  final bool lookAheadMaskActive;

  _GrandStaffHybridTabPainter({
    required this.midiNotes,
    required this.activeClef,
    required this.tonicPitchClass,
    required this.preferFlats,
    required this.lookAheadMaskActive,
  });

  static int _diatonicStepFromC4(int midi) {
    const pcToStep = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];
    final octave = (midi ~/ 12) - 1;
    final pc = ((midi % 12) + 12) % 12;
    return (octave - 4) * 7 + pcToStep[pc];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF64748B)
      ..strokeWidth = 1.0;
    const double lineGap = 8.0;
    const double trebleTop = 14.0;
    const double bassTop = 74.0;
    const double tabTop = 128.0;

    // 5 líneas Clave de Sol
    for (int i = 0; i < 5; i++) {
      final y = trebleTop + i * lineGap;
      canvas.drawLine(Offset(16, y), Offset(size.width - 12, y), linePaint);
    }
    // 5 líneas Clave de Fa
    for (int i = 0; i < 5; i++) {
      final y = bassTop + i * lineGap;
      canvas.drawLine(Offset(16, y), Offset(size.width - 12, y), linePaint);
    }
    // Línea punteada de Do Central (C4) puente entre claves
    final midCY = trebleTop + 5 * lineGap + 10;
    final midCPaint = Paint()
      ..color = const Color(0xFFD97706).withValues(alpha: 0.45)
      ..strokeWidth = 1.0;
    for (double x = 52; x < size.width - 16; x += 8) {
      canvas.drawLine(Offset(x, midCY), Offset(x + 4, midCY), midCPaint);
    }

    // Llave vertical del Gran Pentagrama + Barra divisoria central
    canvas.drawLine(const Offset(16, trebleTop), const Offset(16, bassTop + 4 * lineGap),
        Paint()..color = const Color(0xFF0F172A)..strokeWidth = 2.2);
    final midBarX = size.width * 0.56;
    canvas.drawLine(Offset(midBarX, trebleTop), Offset(midBarX, bassTop + 4 * lineGap), linePaint);

    // Símbolos de clave
    _drawText(canvas, activeClef.symbol, const Offset(22, trebleTop + 4),
        const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F766E)));
    _drawText(canvas, 'F:', const Offset(22, bassTop + 6),
        const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)));
    _drawText(canvas, 'C4', Offset(size.width - 30, midCY - 7),
        const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFFD97706)));

    // Tablatura Híbrida (línea de referencia + ritmo)
    _drawText(canvas, 'TAB', const Offset(18, tabTop + 2),
        const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF4F46E5)));
    canvas.drawLine(
      Offset(48, tabTop + 8),
      Offset(size.width - 12, tabTop + 8),
      Paint()..color = const Color(0xFFCBD5E1)..strokeWidth = 1.2,
    );

    // Dibujar notas activas (bloque 1: acorde/arpegio, bloque 2: vista anticipada chunking)
    final notesToShow = midiNotes.isEmpty ? [60, 64, 67] : midiNotes;
    final startX = 68.0;
    final spacing = ((size.width - 96) / notesToShow.length.clamp(3, 10)).clamp(26.0, 56.0);

    for (int i = 0; i < notesToShow.length; i++) {
      final midi = notesToShow[i];
      final x = startX + i * spacing;
      if (x > size.width - 24) break;
      final step = _diatonicStepFromC4(midi);
      final isTreble = midi >= 60;
      final double y;
      if (isTreble) {
        // E4 (step 2) está en la línea inferior de Sol (trebleTop + 4*lineGap)
        y = (trebleTop + 4 * lineGap) - (step - 2) * (lineGap / 2);
      } else {
        // G2 (step -12) está en la línea inferior de Fa (bassTop + 4*lineGap)
        y = (bassTop + 4 * lineGap) - (step + 12) * (lineGap / 2);
      }

      final isRoot = (midi % 12) == tonicPitchClass;
      final noteColor = isRoot ? const Color(0xFF0F766E) : const Color(0xFF0F172A);

      // Línea adicional para C4
      if (midi == 60 || midi == 61) {
        canvas.drawLine(Offset(x - 9, y), Offset(x + 9, y), Paint()..color = noteColor..strokeWidth = 1.2);
      }

      // Alteración (# o b)
      final name = MusicTheory.noteName(midi, preferFlats: preferFlats, includeOctave: false);
      if (name.contains('#') || name.contains('b')) {
        _drawText(
          canvas,
          name.contains('#') ? '♯' : '♭',
          Offset(x - 14, y - 7),
          TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: noteColor),
        );
      }

      // Cabeza de nota + plica
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 10, height: 7.5),
        Paint()..color = noteColor,
      );
      canvas.drawLine(
        Offset(x + 4.5, y),
        Offset(x + 4.5, y - 22),
        Paint()..color = noteColor..strokeWidth = 1.4,
      );

      // Tablatura híbrida: número de traste + plica rítmica inferior
      final (strNum, fretNum) = _bestGuitarFret(midi);
      _drawText(
        canvas,
        'c$strNum:t$fretNum',
        Offset(x - 13, tabTop + 1),
        const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF4F46E5)),
      );
      canvas.drawLine(
        Offset(x, tabTop + 13),
        Offset(x, tabTop + 23),
        Paint()..color = const Color(0xFF4F46E5)..strokeWidth = 1.3,
      );
    }

    // Cortina de entrenamiento ocular Look Ahead (oculta compás activo)
    if (lookAheadMaskActive) {
      final maskRect = Rect.fromLTWH(52, trebleTop - 6, midBarX - 54, bassTop + 4 * lineGap - trebleTop + 14);
      canvas.drawRRect(
        RRect.fromRectAndRadius(maskRect, const Radius.circular(8)),
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.86),
      );
      _drawText(
        canvas,
        'COMPÁS ACTIVO OCULTO\nLee el siguiente bloque →',
        Offset(maskRect.left + 16, maskRect.center.dy - 14),
        const TextStyle(color: Color(0xFF5EEAD4), fontSize: 11, fontWeight: FontWeight.w700),
      );
    }
  }

  (int, int) _bestGuitarFret(int midi) {
    for (int i = 0; i < MusicTheory.guitarOpenStringsHighToLow.length; i++) {
      final open = MusicTheory.guitarOpenStringsHighToLow[i];
      final fret = midi - open;
      if (fret >= 0 && fret <= 12) {
        return (i + 1, fret);
      }
    }
    return (3, (midi - 55).clamp(0, 15));
  }

  void _drawText(Canvas canvas, String text, Offset pos, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _GrandStaffHybridTabPainter old) =>
      old.midiNotes != midiNotes ||
      old.activeClef != activeClef ||
      old.lookAheadMaskActive != lookAheadMaskActive ||
      old.preferFlats != preferFlats;
}
