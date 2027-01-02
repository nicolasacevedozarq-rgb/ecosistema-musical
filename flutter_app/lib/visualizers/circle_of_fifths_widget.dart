import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/music/music_theory.dart';

class CircleOfFifthsWidget extends StatelessWidget {
  final int selectedIndex;
  final bool preferFlats;
  final ValueChanged<int> onKeySelected;

  const CircleOfFifthsWidget({
    super.key,
    required this.selectedIndex,
    required this.preferFlats,
    required this.onKeySelected,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.min(constraints.maxWidth, constraints.maxHeight);
          return GestureDetector(
            onTapDown: (details) {
              final center = Offset(size / 2, size / 2);
              final pos = details.localPosition - center;
              final dist = pos.distance;
              if (dist < size * 0.16 || dist > size * 0.49) return;
              var angle = math.atan2(pos.dy, pos.dx) + math.pi / 2 + math.pi / 12;
              if (angle < 0) angle += 2 * math.pi;
              final sector = ((angle / (2 * math.pi)) * 12).floor() % 12;
              onKeySelected(sector);
            },
            child: CustomPaint(
              size: Size(size, size),
              painter: _CircleOfFifthsPainter(
                selectedIndex: selectedIndex,
                preferFlats: preferFlats,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CircleOfFifthsPainter extends CustomPainter {
  final int selectedIndex;
  final bool preferFlats;

  _CircleOfFifthsPainter({
    required this.selectedIndex,
    required this.preferFlats,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.47;
    final midR = size.width * 0.31;
    final innerR = size.width * 0.175;
    const sweep = (2 * math.pi) / 12;

    final borderPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (int i = 0; i < 12; i++) {
      final key = MusicTheory.circleOfFifths[i];
      final startAngle = -math.pi / 2 - sweep / 2 + i * sweep;
      final isSelected = i == selectedIndex;
      final isSubdominant = i == (selectedIndex + 11) % 12;
      final isDominant = i == (selectedIndex + 1) % 12;

      // Sector Mayor (anillo exterior)
      final majorColor = isSelected
          ? const Color(0xFF0F766E)
          : (isSubdominant || isDominant)
              ? const Color(0xFFCCFBF1)
              : (i.isEven ? const Color(0xFFF8FAFC) : const Color(0xFFF1F5F9));

      final majorPath = Path()
        ..arcTo(Rect.fromCircle(center: center, radius: outerR), startAngle, sweep, false)
        ..arcTo(Rect.fromCircle(center: center, radius: midR), startAngle + sweep, -sweep, false)
        ..close();

      canvas.drawPath(majorPath, Paint()..color = majorColor);
      canvas.drawPath(majorPath, borderPaint);

      // Sector Relativo menor (anillo interior)
      final minorColor = isSelected
          ? const Color(0xFF134E4A)
          : (isSubdominant || isDominant)
              ? const Color(0xFFE0F2FE)
              : const Color(0xFFFFFFFF);

      final minorPath = Path()
        ..arcTo(Rect.fromCircle(center: center, radius: midR), startAngle, sweep, false)
        ..arcTo(Rect.fromCircle(center: center, radius: innerR), startAngle + sweep, -sweep, false)
        ..close();

      canvas.drawPath(minorPath, Paint()..color = minorColor);
      canvas.drawPath(minorPath, borderPaint);

      // Etiquetas de texto
      final midAngle = startAngle + sweep / 2;
      final majorPos = Offset(
        center.dx + (outerR + midR) * 0.5 * math.cos(midAngle),
        center.dy + (outerR + midR) * 0.5 * math.sin(midAngle),
      );
      final minorPos = Offset(
        center.dx + (midR + innerR) * 0.5 * math.cos(midAngle),
        center.dy + (midR + innerR) * 0.5 * math.sin(midAngle),
      );

      final majorLabel = key.enharmonicMajorLabel != null
          ? '${key.majorLabel}/${key.enharmonicMajorLabel}'
          : key.displayMajor(preferFlats);

      _drawCenteredText(
        canvas,
        majorLabel,
        majorPos,
        TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF0F172A),
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
          fontSize: key.enharmonicMajorLabel != null ? size.width * 0.036 : size.width * 0.044,
        ),
      );

      _drawCenteredText(
        canvas,
        key.displayMinor(preferFlats),
        minorPos,
        TextStyle(
          color: isSelected ? const Color(0xFF99F6E4) : const Color(0xFF475569),
          fontWeight: FontWeight.w600,
          fontSize: size.width * 0.033,
        ),
      );
    }

    // Centro informativo: armadura y relación T-S-D
    canvas.drawCircle(center, innerR, Paint()..color = const Color(0xFF0F172A));
    final current = MusicTheory.circleOfFifths[selectedIndex];
    final acc = current.displayAccidentals(preferFlats);
    final accLabel = acc == 0
        ? '0 alt.'
        : acc > 0
            ? '$acc♯'
            : '${acc.abs()}♭';

    _drawCenteredText(
      canvas,
      current.displayMajor(preferFlats),
      center.translate(0, -size.width * 0.035),
      TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size.width * 0.06),
    );
    _drawCenteredText(
      canvas,
      '$accLabel • ${current.displayMinor(preferFlats)}',
      center.translate(0, size.width * 0.035),
      TextStyle(color: const Color(0xFF5EEAD4), fontWeight: FontWeight.w600, fontSize: size.width * 0.033),
    );
  }

  void _drawCenteredText(Canvas canvas, String text, Offset pos, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CircleOfFifthsPainter old) =>
      old.selectedIndex != selectedIndex || old.preferFlats != preferFlats;
}
