import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/curriculum/curriculum_data.dart';
import '../core/curriculum/curriculum_models.dart';

/// Grafo de Conocimiento Interactivo (T0–T7) con las 4 aristas tipificadas
/// (prerequisite, lateral, instrument_bridge, remedial) y anillos de dominio bayesiano.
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

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 310,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              // Aristas tipificadas del Grafo
              CustomPaint(
                size: size,
                painter: _GraphEdgesPainter(selectedConceptId: selectedConceptId),
              ),
              // Nodos interactivos T0..T7
              ...CurriculumData.concepts.map((concept) {
                final left = concept.graphX * (size.width - 76) + 12;
                final top = concept.graphY * (size.height - 64) + 12;
                final prog = progressMap[concept.id];
                final mastery = prog?.masteryProbability ?? 0.35;
                final isSelected = concept.id == selectedConceptId;
                final territoryColor = CurriculumData.territories
                    .firstWhere((t) => t.id == concept.courseId)
                    .color;

                return Positioned(
                  left: left,
                  top: top,
                  child: GestureDetector(
                    onTap: () => onConceptSelected(concept.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 68,
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? territoryColor : const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.white : territoryColor,
                          width: isSelected ? 2.2 : 1.4,
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(color: territoryColor.withValues(alpha: 0.55), blurRadius: 12)]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                concept.courseId,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected ? Colors.white : territoryColor,
                                ),
                              ),
                              Text(
                                '${(mastery * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            concept.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 8.5,
                              height: 1.12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: mastery.clamp(0.05, 1.0),
                              minHeight: 3.5,
                              backgroundColor: Colors.white12,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                mastery >= 0.75 ? const Color(0xFF34D399) : const Color(0xFF38BDF8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              // Leyenda de las 4 aristas tipificadas
              Positioned(
                left: 12,
                bottom: 8,
                right: 12,
                child: Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: ConceptEdgeRole.values.map((role) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 2.5,
                          color: role.color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          role.labelEs,
                          style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GraphEdgesPainter extends CustomPainter {
  final String selectedConceptId;
  _GraphEdgesPainter({required this.selectedConceptId});

  @override
  void paint(Canvas canvas, Size size) {
    final posById = <String, Offset>{};
    for (final c in CurriculumData.concepts) {
      posById[c.id] = Offset(
        c.graphX * (size.width - 76) + 46,
        c.graphY * (size.height - 64) + 34,
      );
    }

    for (final edge in CurriculumData.edges) {
      final p1 = posById[edge.sourceId];
      final p2 = posById[edge.targetId];
      if (p1 == null || p2 == null) continue;

      final isHighlighted = edge.sourceId == selectedConceptId || edge.targetId == selectedConceptId;
      final paint = Paint()
        ..color = edge.role.color.withValues(alpha: isHighlighted ? 0.95 : 0.35)
        ..strokeWidth = isHighlighted ? 2.2 : 1.2
        ..style = PaintingStyle.stroke;

      if (edge.role == ConceptEdgeRole.remedial) {
        // Línea punteada para rutas remediales
        _drawDashedLine(canvas, p1, p2, paint);
      } else {
        canvas.drawLine(p1, p2, paint);
      }

      // Punta de flecha
      final angle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
      final tip = Offset(p2.dx - 24 * math.cos(angle), p2.dy - 18 * math.sin(angle));
      const arrowLen = 7.0;
      final leftWing = Offset(
        tip.dx - arrowLen * math.cos(angle - 0.5),
        tip.dy - arrowLen * math.sin(angle - 0.5),
      );
      final rightWing = Offset(
        tip.dx - arrowLen * math.cos(angle + 0.5),
        tip.dy - arrowLen * math.sin(angle + 0.5),
      );
      canvas.drawLine(tip, leftWing, paint);
      canvas.drawLine(tip, rightWing, paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final totalDist = (p2 - p1).distance;
    const dash = 5.0;
    const gap = 4.0;
    double d = 0;
    while (d < totalDist) {
      final t1 = d / totalDist;
      final t2 = math.min(totalDist, d + dash) / totalDist;
      canvas.drawLine(Offset.lerp(p1, p2, t1)!, Offset.lerp(p1, p2, t2)!, paint);
      d += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _GraphEdgesPainter old) => old.selectedConceptId != selectedConceptId;
}

/// Gráfica de Decaimiento Escalonado por Almacenamiento (Leyes de Jost y Bjork) + Zona Bayesiana 75–80%
class StorageDecayChartWidget extends StatelessWidget {
  final double currentHalfLifeDays;

  const StorageDecayChartWidget({super.key, required this.currentHalfLifeDays});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Storage-Scaled Decay & Zona Bayesiana (75%–80%)',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Vida media: ${currentHalfLifeDays.toStringAsFixed(1)} d',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _DecayPainter(currentHalfLifeDays: currentHalfLifeDays),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecayPainter extends CustomPainter {
  final double currentHalfLifeDays;
  _DecayPainter({required this.currentHalfLifeDays});

  @override
  void paint(Canvas canvas, Size size) {
    // Banda óptima 75%-80%
    final y80 = size.height * (1 - 0.80);
    final y75 = size.height * (1 - 0.75);
    canvas.drawRect(
      Rect.fromLTRB(0, y80, size.width, y75),
      Paint()..color = const Color(0xFF14B8A6).withValues(alpha: 0.28),
    );

    // Ejes base
    final axisPaint = Paint()..color = const Color(0xFFCBD5E1)..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), axisPaint);
    canvas.drawLine(const Offset(0, 0), Offset(0, size.height), axisPaint);

    // Curva 1: Recién introducido (7 días)
    _drawCurve(canvas, size, 7.0, const Color(0xFF94A3B8), dashed: true);
    // Curva 2: Consolidado (40 ensayos -> ~88% a 90 días, vida media ~487d)
    _drawCurve(canvas, size, 487.0, const Color(0xFF0F766E), dashed: false);
    // Curva 3: Estado actual del usuario
    _drawCurve(canvas, size, currentHalfLifeDays.clamp(7.0, 500.0), const Color(0xFF0284C7), dashed: false);
  }

  void _drawCurve(Canvas canvas, Size size, double halfLife, Color color, {required bool dashed}) {
    final path = Path();
    const maxDays = 90.0;
    for (int i = 0; i <= 45; i++) {
      final day = (i / 45.0) * maxDays;
      final retention = math.pow(2.0, -day / halfLife).toDouble().clamp(0.05, 1.0);
      final x = (day / maxDays) * size.width;
      final y = size.height * (1.0 - retention);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = dashed ? 1.5 : 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _DecayPainter old) => old.currentHalfLifeDays != currentHalfLifeDays;
}
