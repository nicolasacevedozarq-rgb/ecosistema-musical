import 'package:material_ui/material_ui.dart';
import '../core/curriculum/curriculum_data.dart';
import '../core/curriculum/curriculum_models.dart';
import '../core/state/app_controller.dart';
import '../visualizers/knowledge_graph_widget.dart';
import '../visualizers/piano_roll_widget.dart';
import 'onboarding_dialog.dart';

class AcademyGraphScreen extends StatefulWidget {
  final EcosystemController controller;
  const AcademyGraphScreen({super.key, required this.controller});

  @override
  State<AcademyGraphScreen> createState() => _AcademyGraphScreenState();
}

class _AcademyGraphScreenState extends State<AcademyGraphScreen> {
  final Set<String> _ergonomicsChecked = {'Columna alineada y hombros libres'};

  static const _ergonomicsItems = [
    'Columna alineada y hombros libres',
    'Muñeca neutra sin flexión forzada (guitarra/piano)',
    'Mandíbula suelta y apoyo diafragmático elástico (canto)',
    'Volumen cómodo para evitar fatiga auditiva',
  ];

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final selectedConcept = CurriculumData.concepts.firstWhere(
      (n) => n.id == c.selectedConceptId,
      orElse: () => CurriculumData.concepts.first,
    );
    final prog = c.progressMap[selectedConcept.id]!;
    final relatedEdges = CurriculumData.edges
        .where((e) => e.sourceId == selectedConcept.id || e.targetId == selectedConcept.id)
        .toList();

    final recommendedId = c.nextRecommendedConceptId;
    final recommendedConcept = CurriculumData.concepts.firstWhere(
      (n) => n.id == recommendedId,
      orElse: () => CurriculumData.concepts.first,
    );
    final recommendedStep = KnowledgeGraphWidget.stepNumberFor(recommendedId);
    final recommendedLevel = KnowledgeGraphWidget.levelBadgeFor(recommendedId);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Guía Principal: Empieza aquí (de Básico Paso 1 a Avanzado Paso 12)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF134E4A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$recommendedLevel  •  TU PASO RECOMENDADO: PASO $recommendedStep DE 12',
                      style: const TextStyle(
                        color: Color(0xFF5EEAD4),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Siguiente meta: ${recommendedConcept.title}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      recommendedConcept.conceptPractice,
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => c.startPracticeForConcept(recommendedConcept.id),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF14B8A6),
                        foregroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text('Practicar Paso $recommendedStep'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => OnboardingDiagnosticDialog(controller: c),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF5EEAD4)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      ),
                      icon: const Icon(Icons.tune_rounded, size: 17),
                      label: Text(c.onboardingCompleted ? 'Recalibrar Nivel' : 'Test Diagnóstico'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Cabecera KPI
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _kpiCard('Ruta Musical', 'Paso $recommendedStep / 12', 'De Básico a Avanzado', const Color(0xFF0F766E)),
              _kpiCard(
                'Dominio Global',
                '${(c.overallMastery * 100).round()}%',
                'Zona óptima: 75% – 80%',
                const Color(0xFF0284C7),
              ),
              _kpiCard(
                'Memoria Activa',
                '${c.averageHalfLifeDays.toStringAsFixed(1)} días',
                'Escala de 7 a 30+ días',
                const Color(0xFF7C3AED),
              ),
              _kpiCard(
                'Logros White Hat',
                '${c.unlockedAchievementCodes.length} logros',
                'Sentido • Maestría • Creación',
                const Color(0xFFD97706),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Mapa Progresivo Paso 1 -> Paso 12 + Inspector del Paso (Layout Tablet 2 columnas)
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 960;
              final graphPanel = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ruta de Aprendizaje Progresiva (Nivel 1 Básico → Nivel 5 Avanzado)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Empieza por el Paso 1 (Sonido y Oído) y desciende nivel por nivel hasta Armonía Funcional y DAW.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 10),
                  KnowledgeGraphWidget(
                    selectedConceptId: c.selectedConceptId,
                    progressMap: c.progressMap,
                    onConceptSelected: c.selectConcept,
                  ),
                  const SizedBox(height: 12),
                  StorageDecayChartWidget(currentHalfLifeDays: prog.halfLifeDays),
                ],
              );

              final inspectorPanel = _buildConceptInspector(selectedConcept, prog, relatedEdges, c);

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: graphPanel),
                    const SizedBox(width: 18),
                    Expanded(flex: 4, child: inspectorPanel),
                  ],
                );
              }
              return Column(
                children: [
                  graphPanel,
                  const SizedBox(height: 16),
                  inspectorPanel,
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          // T0: Simulador de Serie Armónica + Ergonomía Pre-Sesión
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 880;
              final harmonicSim = HarmonicSeriesSimulatorWidget(audio: c.audio);
              final ergoCard = Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.accessibility_new_rounded, color: Color(0xFF0F766E), size: 18),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'T0 — Lista de Postura y Ergonomía Pre-Sesión',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ..._ergonomicsItems.map((item) {
                        final checked = _ergonomicsChecked.contains(item);
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: const Color(0xFF0F766E),
                          title: Text(item, style: const TextStyle(fontSize: 12.5)),
                          value: checked,
                          onChanged: (v) {
                            setState(() {
                              if (v == true) {
                                _ergonomicsChecked.add(item);
                              } else {
                                _ergonomicsChecked.remove(item);
                              }
                            });
                          },
                        );
                      }),
                    ],
                  ),
                ),
              );
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: harmonicSim),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: ergoCard),
                  ],
                );
              }
              return Column(children: [harmonicSim, const SizedBox(height: 14), ergoCard]);
            },
          ),
          const SizedBox(height: 22),
          // Catálogo de los 8 Territorios + Pedagogías Integradas
          const Text(
            'Mapa de los 8 Territorios (T0–T7)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 340,
              mainAxisExtent: 148,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: CurriculumData.territories.length,
            itemBuilder: (context, i) {
              final t = CurriculumData.territories[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.color.withValues(alpha: 0.45), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(t.code,
                              style: TextStyle(color: t.color, fontWeight: FontWeight.w800, fontSize: 11.5)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        t.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.3),
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: t.pedagogyFocus
                          .map((p) => Text('• $p',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: t.color)))
                          .toList(),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConceptInspector(
    ConceptNode concept,
    ConceptProgress prog,
    List<ConceptEdge> edges,
    EcosystemController c,
  ) {
    final territory = CurriculumData.territories.firstWhere((t) => t.id == concept.courseId);
    final stepNum = KnowledgeGraphWidget.stepNumberFor(concept.id);
    final levelBadge = KnowledgeGraphWidget.levelBadgeFor(concept.id);
    return Container(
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: territory.color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Paso $stepNum • ${concept.courseId}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      levelBadge,
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: territory.color),
                    ),
                    Text(
                      concept.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Qué es conceptualmente:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 2),
          Text(concept.conceptWhat, style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.35)),
          const SizedBox(height: 10),
          const Text('Cómo se practica en la App:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 2),
          Text(concept.conceptPractice, style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.35)),
          const SizedBox(height: 12),
          // Ciclo de 4 Competencias Obligatorias
          Text(
            'Ciclo de 4 Competencias Obligatorias (${prog.completedCompetencies}/4)',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF0F766E)),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _compBadge('Oído y Canto', prog.earSingingDone),
              _compBadge('Lectura Bloques', prog.chunkReadingDone),
              _compBadge('Referentes', prog.repertoireAnalysisDone),
              _compBadge('Instrumento/Combo', prog.instrumentalPracticeDone),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Conexiones del Grafo:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 6),
          ...edges.take(3).map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: e.role.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${e.role.labelEs}: ${e.explanationEs}',
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => c.startPracticeForConcept(concept.id),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              icon: const Icon(Icons.play_circle_fill_rounded),
              label: const Text('Practicar este Nodo (Sound before Sight)'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compBadge(String label, bool done) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: done ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 13,
            color: done ? const Color(0xFF15803D) : const Color(0xFF64748B),
          ),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, String sub, Color accent) {
    return Container(
      width: 178,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: accent, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}
