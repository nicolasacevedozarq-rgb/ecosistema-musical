import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/curriculum/curriculum_data.dart';
import '../core/curriculum/curriculum_models.dart';

class LearningLevelGroup {
  final int levelNumber;
  final String badge;
  final String title;
  final String subtitle;
  final Color color;
  final List<String> orderedConceptIds;

  const LearningLevelGroup({
    required this.levelNumber,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.orderedConceptIds,
  });
}

/// Mapa de Aprendizaje Progresivo (Básico -> Avanzado, Paso 1 al Paso 12)
/// Organizado en 5 niveles claros desde el inicio musical hasta el nivel profesional,
/// conservando las conexiones tipificadas del Grafo de Conocimiento.
class KnowledgeGraphWidget extends StatelessWidget {
  final String selectedConceptId;
  final Map<String, ConceptProgress> progressMap;
  final ValueChanged<String> onConceptSelected;

  const KnowledgeGraphWidget({
    super.key,
    required this.selectedConceptId,
    required this.progressMap,
    required this.onConceptSelected,
  });

  static const List<LearningLevelGroup> learningLevels = [
    LearningLevelGroup(
      levelNumber: 1,
      badge: 'NIVEL 1 · BÁSICO',
      title: 'Inicio Musical: Sonido, Cuerpo y Oído',
      subtitle: 'Empieza aquí: entiende el sonido, prepara tu postura y entrena tu oído antes de leer notas.',
      color: Color(0xFF0F766E),
      orderedConceptIds: [
        'C_T0_HARMONICS',
        'C_T0_ERGONOMICS',
        'C_T1_AUDIATION',
        'C_T1_VOCAL_DRILLS',
      ],
    ),
    LearningLevelGroup(
      levelNumber: 2,
      badge: 'NIVEL 2 · FUNDAMENTOS',
      title: 'Ritmo, Lectura y Primer Instrumento',
      subtitle: 'Domina el pulso, el Gran Pentagrama y el mapa básico del mástil CAGED.',
      color: Color(0xFF0284C7),
      orderedConceptIds: [
        'C_T3_RHYTHM_METER',
        'C_T2_MULTICLEF',
        'C_T2_CAGED_BRIDGE',
      ],
    ),
    LearningLevelGroup(
      levelNumber: 3,
      badge: 'NIVEL 3 · INTERMEDIO',
      title: 'Escalas, Intervalos, Modos y Acordes',
      subtitle: 'Construye las 12 tonalidades, calcula intervalos rápidos (9 - n) y enlaza cuatríadas.',
      color: Color(0xFF7C3AED),
      orderedConceptIds: [
        'C_T4_SCALES_KEYS',
        'C_T4_INTERVALS_MODES',
        'C_T5_CHORDS_VOICINGS',
      ],
    ),
    LearningLevelGroup(
      levelNumber: 4,
      badge: 'NIVEL 4 · ARMONÍA MODERNA',
      title: 'Armonía Funcional y Cirugía de Canciones',
      subtitle: 'Analiza progresiones reales (T/S/D, dominantes secundarios, sustitutos tritonales).',
      color: Color(0xFFD97706),
      orderedConceptIds: [
        'C_T6_FUNCTIONAL_SURGERY',
      ],
    ),
    LearningLevelGroup(
      levelNumber: 5,
      badge: 'NIVEL 5 · AVANZADO / PRO',
      title: 'Escala–Acorde, Arreglos y Exportación DAW',
      subtitle: 'Tensiones disponibles, semáforo modal en vivo y exportación MIDI/MusicXML.',
      color: Color(0xFF059669),
      orderedConceptIds: [
        'C_T7_CHORD_SCALE_DAW',
      ],
    ),
  ];

  /// Orden lineal recomendado del Paso 1 (inicio musical) al Paso 12 (más avanzado)
  static List<String> get orderedConceptIds =>
      learningLevels.expand((lvl) => lvl.orderedConceptIds).toList();

  static int stepNumberFor(String conceptId) {
    final idx = orderedConceptIds.indexOf(conceptId);
    return idx >= 0 ? idx + 1 : 1;
  }

  static String levelBadgeFor(String conceptId) {
    for (final lvl in learningLevels) {
      if (lvl.orderedConceptIds.contains(conceptId)) return lvl.badge;
    }
    return 'NIVEL 1 · BÁSICO';
  }

  @override
  Widget build(BuildContext context) {
    final conceptById = {for (final c in CurriculumData.concepts) c.id: c};
    final allOrdered = orderedConceptIds;

    // Determina el primer paso aún no dominado (< 75%) para guiar al alumno desde el inicio
    String nextRecommendedId = allOrdered.first;
    for (final id in allOrdered) {
      final m = progressMap[id]?.masteryProbability ?? 0.0;
      if (m < 0.75) {
        nextRecommendedId = id;
        break;
      }
    }

    int runningStep = 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado de guía clara: De Básico (Paso 1) a Avanzado (Paso 12)
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'PASO 1 (INICIO)  →  PASO 12 (AVANZADO)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const Text(
                'Avanza de arriba hacia abajo nivel por nivel. Toca cualquier paso para ver su detalle.',
                style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 5 Niveles Progresivos Claros
          ...List.generate(learningLevels.length, (lvlIdx) {
            final level = learningLevels[lvlIdx];
            final isLastLevel = lvlIdx == learningLevels.length - 1;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera del Nivel
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: level.color.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: level.color, width: 1.2),
                      ),
                      child: Text(
                        level.badge,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        level.title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  level.subtitle,
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                ),
                const SizedBox(height: 10),
                // Pasos ordenados dentro del nivel con flechas direccionales claras
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(level.orderedConceptIds.length, (i) {
                      runningStep++;
                      final stepNum = runningStep;
                      final cid = level.orderedConceptIds[i];
                      final concept = conceptById[cid]!;
                      final prog = progressMap[cid];
                      final mastery = prog?.masteryProbability ?? 0.30;
                      final isSelected = cid == selectedConceptId;
                      final isRecommended = cid == nextRecommendedId;
                      final isMastered = mastery >= 0.75;

                      // Detecta conexiones especiales (puente instrumental o remedial)
                      final hasBridge = CurriculumData.edges.any(
                        (e) =>
                            (e.sourceId == cid || e.targetId == cid) &&
                            e.role == ConceptEdgeRole.instrumentBridge,
                      );

                      return Row(
                        children: [
                          GestureDetector(
                            onTap: () => onConceptSelected(cid),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 140),
                              width: 196,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? level.color
                                    : isRecommended
                                        ? const Color(0xFF172554)
                                        : const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : isRecommended
                                          ? const Color(0xFF38BDF8)
                                          : level.color.withValues(alpha: 0.7),
                                  width: isSelected || isRecommended ? 2.0 : 1.2,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black26,
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: Text(
                                          'Paso $stepNum',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        concept.courseId,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white70 : const Color(0xFF94A3B8),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (isMastered)
                                        const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 15)
                                      else if (isRecommended)
                                        const Text(
                                          'ACTUAL',
                                          style: TextStyle(
                                            color: Color(0xFFFBBF24),
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    concept.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(99),
                                          child: LinearProgressIndicator(
                                            value: mastery.clamp(0.05, 1.0),
                                            minHeight: 5,
                                            backgroundColor: Colors.white12,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              isMastered ? const Color(0xFF34D399) : const Color(0xFF38BDF8),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${(mastery * 100).round()}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (hasBridge) ...[
                                    const SizedBox(height: 4),
                                    const Text(
                                      '↔ Puente Guitarra / Piano',
                                      style: TextStyle(color: Color(0xFFC4B5FD), fontSize: 9.5, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (i < level.orderedConceptIds.length - 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              child: Icon(Icons.arrow_forward_rounded, color: level.color, size: 20),
                            ),
                        ],
                      );
                    }),
                  ),
                ),
                // Flecha vertical hacia el siguiente nivel
                if (!isLastLevel)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        const SizedBox(width: 24),
                        Icon(Icons.arrow_downward_rounded, color: level.color.withValues(alpha: 0.9), size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Al completar este nivel avanzas al Nivel ${level.levelNumber + 1}',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 10.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

/// Gráfica Clara de Curva de Memoria (Storage-Scaled Decay) con ejes rotulados y leyenda en español
class StorageDecayChartWidget extends StatelessWidget {
  final double currentHalfLifeDays;

  const StorageDecayChartWidget({super.key, required this.currentHalfLifeDays});

  @override
  Widget build(BuildContext context) {
    final retention30d = (math.pow(2.0, -30.0 / math.max(1.0, currentHalfLifeDays)) * 100).round();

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
              const Icon(Icons.show_chart_rounded, color: Color(0xFF0F766E), size: 18),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Curva de Memoria: ¿Cuándo necesitas repasar este paso?',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF99F6E4)),
                ),
                child: Text(
                  'Vida media: ${currentHalfLifeDays.toStringAsFixed(1)} d • A 30d: $retention30d%',
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF0F766E)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Cada repaso exitoso alarga tu memoria de 7 días hasta más de 30–90 días. La franja verde marca la zona óptima (75%–80%) para repasar sin olvidar ni aburrirte.',
            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 132,
            width: double.infinity,
            child: CustomPaint(
              painter: _LabeledDecayPainter(currentHalfLifeDays: currentHalfLifeDays),
            ),
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _ChartLegendItem(color: Color(0xFF94A3B8), label: 'Recién aprendido (7 días)'),
              _ChartLegendItem(color: Color(0xFF0284C7), label: 'Tu retención actual'),
              _ChartLegendItem(color: Color(0xFF0F766E), label: 'Consolidado (~88% a 90 días)'),
              _ChartLegendItem(color: Color(0xFF86EFAC), label: 'Franja óptima de repaso (75%–80%)'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _ChartLegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569), fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _LabeledDecayPainter extends CustomPainter {
  final double currentHalfLifeDays;
  _LabeledDecayPainter({required this.currentHalfLifeDays});

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 36.0;
    const bottomPad = 20.0;
    const topPad = 6.0;
    const rightPad = 8.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    double xForDay(double day) => leftPad + (day / 90.0) * chartW;
    double yForPct(double pct) => topPad + (1.0 - pct) * chartH;

    // Líneas guía horizontales y etiquetas Y (100%, 75%, 50%, 0%)
    final gridPaint = Paint()..color = const Color(0xFFE2E8F0)..strokeWidth = 1;
    for (final pct in [1.0, 0.75, 0.50, 0.0]) {
      final y = yForPct(pct);
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + chartW, y), gridPaint);
      _drawText(
        canvas,
        '${(pct * 100).round()}%',
        Offset(2, y - 6),
        const TextStyle(fontSize: 9.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
      );
    }

    // Banda óptima bayesiana 75% - 80%
    canvas.drawRect(
      Rect.fromLTRB(leftPad, yForPct(0.80), leftPad + chartW, yForPct(0.75)),
      Paint()..color = const Color(0xFF14B8A6).withValues(alpha: 0.30),
    );

    // Etiquetas eje X (Hoy, 30d, 60d, 90d)
    for (final day in [0, 30, 60, 90]) {
      final x = xForDay(day.toDouble());
      _drawText(
        canvas,
        day == 0 ? 'Hoy' : '${day}d',
        Offset(x - (day == 90 ? 18 : 8), topPad + chartH + 4),
        const TextStyle(fontSize: 9.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
      );
    }

    // Curva 1: Recién introducido (7 días)
    _drawCurve(canvas, xForDay, yForPct, 7.0, const Color(0xFF94A3B8), 1.6);
    // Curva 2: Consolidado (40 ensayos -> ~88% tras 90 días)
    _drawCurve(canvas, xForDay, yForPct, 487.0, const Color(0xFF0F766E), 2.2);
    // Curva 3: Retención actual del usuario
    _drawCurve(canvas, xForDay, yForPct, currentHalfLifeDays.clamp(7.0, 500.0), const Color(0xFF0284C7), 2.6);
  }

  void _drawCurve(
    Canvas canvas,
    double Function(double) xForDay,
    double Function(double) yForPct,
    double halfLife,
    Color color,
    double width,
  ) {
    final path = Path();
    for (int i = 0; i <= 45; i++) {
      final day = (i / 45.0) * 90.0;
      final r = math.pow(2.0, -day / halfLife).toDouble().clamp(0.03, 1.0);
      final pt = Offset(xForDay(day), yForPct(r));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  void _drawText(Canvas canvas, String text, Offset pos, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _LabeledDecayPainter old) => old.currentHalfLifeDays != currentHalfLifeDays;
}
