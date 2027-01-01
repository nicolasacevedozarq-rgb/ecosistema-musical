import 'package:material_ui/material_ui.dart';
import '../core/curriculum/curriculum_data.dart';
import '../core/music/music_theory.dart';
import '../core/state/app_controller.dart';
import '../visualizers/knowledge_graph_widget.dart';

/// Sesión Adaptativa "Sound before Sight" ordenada de Básico (Paso 1) a Avanzado (Paso 12)
class AdaptiveSessionScreen extends StatelessWidget {
  final EcosystemController controller;
  const AdaptiveSessionScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final q = c.currentQuestion ?? CurriculumData.questions.first;
    final concept = CurriculumData.concepts.firstWhere(
      (n) => n.id == q.conceptId,
      orElse: () => CurriculumData.concepts.first,
    );
    final prog = c.progressMap[q.conceptId]!;
    final feedback = c.lastFeedback;
    final accuracyPct = c.sessionTrials == 0 ? 78 : ((c.sessionCorrect / c.sessionTrials) * 100).round();
    final stepNum = KnowledgeGraphWidget.stepNumberFor(concept.id);
    final levelBadge = KnowledgeGraphWidget.levelBadgeFor(concept.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Barra superior de Nivel/Paso + Contexto Auditivo (MLT) + Multiplicador Tonal
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _pill(Icons.stairs_rounded, '$levelBadge • Paso $stepNum/12', const Color(0xFF14B8A6)),
                    _pill(Icons.music_note_rounded, 'Tonalidad: ${c.activeKeyName}', const Color(0xFF38BDF8)),
                    _pill(Icons.verified_rounded, 'Precisión: $accuracyPct% (Meta 75–80%)', const Color(0xFFFBBF24)),
                    DropdownButton<ContextAuditoryMode>(
                      value: c.auditoryContext,
                      dropdownColor: const Color(0xFF1E293B),
                      style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                      underline: const SizedBox.shrink(),
                      items: ContextAuditoryMode.values
                          .map((m) => DropdownMenuItem(value: m, child: Text('Contexto: ${m.labelEs}')))
                          .toList(),
                      onChanged: (m) {
                        if (m != null) c.setAuditoryContext(m);
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: c.toggleDrone,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.audio.isDroneActive ? const Color(0xFFFBBF24) : const Color(0xFF5EEAD4),
                      ),
                      icon: Icon(c.audio.isDroneActive ? Icons.volume_off_rounded : Icons.graphic_eq_rounded, size: 16),
                      label: Text(c.audio.isDroneActive ? 'Detener Drone' : 'Drone -22 dB (D)'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Tarjeta principal del reto
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [BoxShadow(color: Color(0x0D0F172A), blurRadius: 12, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCCFBF1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Paso $stepNum (${concept.courseId}) • ${concept.title}',
                            style: const TextStyle(color: Color(0xFF0F766E), fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                        ),
                        Text(
                          'Dominio: ${(prog.masteryProbability * 100).round()}% • Vida media: ${prog.halfLifeDays}d',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Paso 1: Sound before Sight
                    Container(
                      padding: const EdgeInsets.all(14),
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
                                const Text(
                                  'Paso 1 — Audiación (Sound before Sight)',
                                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F766E)),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  q.soundBeforeSightInstruction,
                                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.icon(
                            onPressed: c.playCurrentQuestionStimulus,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF0F766E),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                            icon: const Icon(Icons.volume_up_rounded),
                            label: const Text('Escuchar Estímulo (SPACE)'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      q.promptEs,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), height: 1.35),
                    ),
                    const SizedBox(height: 16),
                    // Opciones de respuesta (con atajos numéricos 1-3)
                    ...List.generate(q.answers.length, (i) {
                      final opt = q.answers[i];
                      final answered = feedback != null;
                      Color borderColor = const Color(0xFFCBD5E1);
                      Color bgColor = const Color(0xFFF8FAFC);
                      if (answered && opt.isCorrect) {
                        borderColor = const Color(0xFF16A34A);
                        bgColor = const Color(0xFFDCFCE7);
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: answered ? null : () => c.submitAnswer(opt),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor, width: 1.5),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: const Color(0xFF0F172A),
                                  child: Text('${i + 1}',
                                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    opt.labelEs,
                                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    // Retroalimentación explicativa basada en el Grafo de Conocimiento
                    if (feedback != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: feedback.isCorrect ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: feedback.isCorrect ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                            width: 1.6,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  feedback.isCorrect ? Icons.check_circle_rounded : Icons.lightbulb_rounded,
                                  color: feedback.isCorrect ? const Color(0xFF059669) : const Color(0xFFD97706),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    feedback.isCorrect
                                        ? '¡Excelente! Retroalimentación del Grafo'
                                        : 'Retroalimentación Explicativa (Aprendizaje sin penalización)',
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                  ),
                                ),
                                Text(
                                  'Dominio: ${(feedback.masteryBefore * 100).round()}% → ${(feedback.masteryAfter * 100).round()}%',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F766E)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(feedback.explanationEs, style: const TextStyle(fontSize: 13.5, height: 1.4)),
                            const SizedBox(height: 6),
                            Text(
                              'Conexión teórica: ${feedback.graphHintEs}',
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569), fontStyle: FontStyle.italic),
                            ),
                            if (feedback.remedialConceptId != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFFCD34D)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.alt_route_rounded, color: Color(0xFFD97706), size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        feedback.remedialReasonEs ??
                                            'Ruta remedial activada para reforzar el prerequisito en el grafo.',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => c.startPracticeForConcept(feedback.remedialConceptId!),
                                      child: const Text('Ir a Ruta Remedial'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                FilledButton.icon(
                                  onPressed: c.loadNextAdaptiveQuestion,
                                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: const Text('Siguiente Reto Óptimo (ENTER)'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Selector rápido de rotación tonal (Multiplicador Tonal 12 escalas)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Multiplicador Tonal (rota el reto por las 12 tonalidades prácticas):',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: List.generate(12, (idx) {
                        final k = MusicTheory.circleOfFifths[idx];
                        final selected = idx == c.selectedCircleIndex;
                        return ChoiceChip(
                          selected: selected,
                          label: Text(k.displayMajor(c.preferFlats)),
                          selectedColor: const Color(0xFF0F766E),
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : const Color(0xFF0F172A),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onSelected: (_) => c.selectCircleKey(idx, playPreview: true),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
