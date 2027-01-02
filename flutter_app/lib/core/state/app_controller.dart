import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../audio/audio_engine.dart';
import '../curriculum/curriculum_data.dart';
import '../curriculum/curriculum_models.dart';
import '../music/music_theory.dart';

class AttemptFeedback {
  final bool isCorrect;
  final String explanationEs;
  final String graphHintEs;
  final String? remedialConceptId;
  final String? remedialReasonEs;
  final double masteryBefore;
  final double masteryAfter;
  final double halfLifeDays;
  final bool inOptimalZone;

  const AttemptFeedback({
    required this.isCorrect,
    required this.explanationEs,
    required this.graphHintEs,
    this.remedialConceptId,
    this.remedialReasonEs,
    required this.masteryBefore,
    required this.masteryAfter,
    required this.halfLifeDays,
    required this.inOptimalZone,
  });
}

class VocalDiagnosisResult {
  final String code;
  final String labelEs;
  final String correctionEs;
  final double centsDeviation;
  final bool isPass;
  final bool isPrecise;

  const VocalDiagnosisResult({
    required this.code,
    required this.labelEs,
    required this.correctionEs,
    required this.centsDeviation,
    required this.isPass,
    required this.isPrecise,
  });
}

/// Controlador maestro offline-first con motor bayesiano (75%-80%),
/// Storage-Scaled Decay y sincronización de los 4 visualizadores vectoriales.
class EcosystemController extends ChangeNotifier {
  static const _storageKeyState = 'ecosistema_musical_offline_state_v1';

  final LocalAudioEngine audio = LocalAudioEngine();

  // Perfil y onboarding diagnóstico
  bool onboardingCompleted = false;
  String displayName = 'Músico Explorador';
  String primaryInstrument = 'guitar'; // guitar, piano, voice, integral
  double diagnosticEarScore = 0.50;
  double diagnosticMotorScore = 0.50;
  double diagnosticTheoryScore = 0.35;
  String vocalRangeLabel = 'C3 – G3';

  // Navegación principal (5 módulos + atajos Windows)
  int activeTabIndex = 0; // 0: Academia/Grafo, 1: Sesión Adaptativa, 2: Consulta 4-Sync, 3: Cabina Vocal/Oído, 4: Lab Pro & Cirugía

  // Estado sincronizado entre Círculo de Quintas, Teclado, Mástil CAGED y Pentagrama
  int selectedCircleIndex = 0; // 0 = C / Am
  bool preferFlats = false;
  TuningSystem tuningSystem = TuningSystem.tet12;
  ContextAuditoryMode auditoryContext = ContextAuditoryMode.cadence;
  String selectedScaleName = 'Mayor (Jónica)';
  String selectedChordQuality = 'Maj7';
  int selectedChordInversion = 0;
  String selectedCagedShape = 'C';
  String selectedFretZone = 'all'; // all, 0-5, 5-9, 9-12
  ClefType selectedClef = ClefType.treble;
  bool lookAheadHideActiveMeasure = false;
  List<int> activeMidiNotes = [60, 64, 67, 71];
  String activeSelectionLabel = 'CMaj7 (I en Do Mayor)';

  // Estado del Grafo de Conocimiento y Motor Bayesiano (inicia siempre en Paso 1: Inicio Musical)
  String selectedConceptId = 'C_T0_HARMONICS';
  final Map<String, ConceptProgress> progressMap = {};
  final List<String> unlockedAchievementCodes = [];

  // Sesión adaptativa activa
  AdaptiveQuestion? currentQuestion;
  AttemptFeedback? lastFeedback;
  int sessionTrials = 0;
  int sessionCorrect = 0;

  // Sincronización offline-first
  String syncStatus = 'Offline-First local activo';
  DateTime? lastSyncedAt;

  EcosystemController() {
    _initDefaults();
    _loadFromLocalStorage();
  }

  KeySignatureInfo get activeKey => MusicTheory.circleOfFifths[selectedCircleIndex];
  int get activeTonicPitchClass => activeKey.pitchClass;
  String get activeKeyName => activeKey.displayMajor(preferFlats);
  String get activeRelativeMinorName => activeKey.displayMinor(preferFlats);

  double get overallMastery {
    if (progressMap.isEmpty) return 0.35;
    final sum = progressMap.values.fold<double>(0.0, (a, b) => a + b.masteryProbability);
    return sum / progressMap.length;
  }

  double get averageHalfLifeDays {
    if (progressMap.isEmpty) return 7.0;
    final sum = progressMap.values.fold<double>(0.0, (a, b) => a + b.halfLifeDays);
    return sum / progressMap.length;
  }

  void _initDefaults() {
    final now = DateTime.now();
    for (final c in CurriculumData.concepts) {
      progressMap[c.id] = ConceptProgress(
        conceptId: c.id,
        masteryProbability: c.difficultyTier == 1 ? 0.45 : 0.28,
        storageStrength: 1.0,
        halfLifeDays: 7.0,
        totalTrials: 0,
        correctTrials: 0,
        consecutiveMisses: 0,
        earSingingDone: false,
        chunkReadingDone: false,
        repertoireAnalysisDone: false,
        instrumentalPracticeDone: false,
        keysMastered: const [],
        lastPracticedAt: now,
        nextReviewAt: now,
      );
    }
    currentQuestion = _pickOptimalQuestion();
  }

  Future<void> _loadFromLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKeyState);
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        onboardingCompleted = map['onboardingCompleted'] as bool? ?? false;
        displayName = map['displayName'] as String? ?? displayName;
        primaryInstrument = map['primaryInstrument'] as String? ?? primaryInstrument;
        diagnosticEarScore = (map['diagnosticEarScore'] as num?)?.toDouble() ?? 0.5;
        diagnosticMotorScore = (map['diagnosticMotorScore'] as num?)?.toDouble() ?? 0.5;
        diagnosticTheoryScore = (map['diagnosticTheoryScore'] as num?)?.toDouble() ?? 0.35;
        vocalRangeLabel = map['vocalRangeLabel'] as String? ?? vocalRangeLabel;
        final progJson = map['progress'] as Map<String, dynamic>?;
        if (progJson != null) {
          for (final entry in progJson.entries) {
            progressMap[entry.key] = ConceptProgress.fromJson(entry.value as Map<String, dynamic>);
          }
        }
        final achs = map['achievements'] as List<dynamic>?;
        if (achs != null) {
          unlockedAchievementCodes
            ..clear()
            ..addAll(achs.cast<String>());
        }
        currentQuestion = _pickOptimalQuestion();
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveToLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'onboardingCompleted': onboardingCompleted,
        'displayName': displayName,
        'primaryInstrument': primaryInstrument,
        'diagnosticEarScore': diagnosticEarScore,
        'diagnosticMotorScore': diagnosticMotorScore,
        'diagnosticTheoryScore': diagnosticTheoryScore,
        'vocalRangeLabel': vocalRangeLabel,
        'progress': progressMap.map((k, v) => MapEntry(k, v.toJson())),
        'achievements': unlockedAchievementCodes,
        'clientUpdatedAt': DateTime.now().toIso8601String(),
      };
      await prefs.setString(_storageKeyState, jsonEncode(payload));
    } catch (_) {}
  }

  void setTab(int idx) {
    if (activeTabIndex == idx) return;
    if (activeTabIndex == 3 && audio.isDroneActive) {
      // Pausar audio continuo si el usuario cambia de cabina si lo prefiere, manteniendo control manual
    }
    activeTabIndex = idx.clamp(0, 4);
    notifyListeners();
  }

  void completeOnboarding({
    required String name,
    required String instrument,
    required String vocalRange,
    required double earScore,
    required double motorScore,
    required double theoryScore,
    required TuningSystem tuning,
  }) {
    displayName = name.trim().isEmpty ? 'Músico Explorador' : name.trim();
    primaryInstrument = instrument;
    vocalRangeLabel = vocalRange;
    diagnosticEarScore = earScore;
    diagnosticMotorScore = motorScore;
    diagnosticTheoryScore = theoryScore;
    tuningSystem = tuning;
    onboardingCompleted = true;

    for (final c in CurriculumData.concepts) {
      final p = progressMap[c.id]!;
      final calibrated = (c.courseId == 'T0' || c.courseId == 'T1')
          ? earScore.clamp(0.22, 0.84)
          : theoryScore.clamp(0.18, 0.80);
      progressMap[c.id] = p.copyWith(masteryProbability: calibrated);
    }
    _unlockAchievement('SOUND_BEFORE_SIGHT_INIT');
    currentQuestion = _pickOptimalQuestion();
    _saveToLocalStorage();
    syncWithBackend();
    notifyListeners();
  }

  void selectConcept(String conceptId) {
    selectedConceptId = conceptId;
    notifyListeners();
  }

  void setTuningSystem(TuningSystem system) {
    tuningSystem = system;
    if (audio.isDroneActive) {
      audio.startDrone(tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem);
    }
    notifyListeners();
  }

  void setAuditoryContext(ContextAuditoryMode mode) {
    auditoryContext = mode;
    notifyListeners();
  }

  void toggleEnharmonicPreference() {
    preferFlats = !preferFlats;
    _refreshSynchronizedVisualizers(playAudio: false);
    notifyListeners();
  }

  void selectCircleKey(int circleIndex, {bool playPreview = true}) {
    selectedCircleIndex = circleIndex % 12;
    _refreshSynchronizedVisualizers(playAudio: playPreview);
    if (audio.isDroneActive) {
      audio.startDrone(tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem);
    }
    notifyListeners();
  }

  void selectScale(String scaleName, {bool playPreview = true}) {
    selectedScaleName = scaleName;
    activeMidiNotes = MusicTheory.buildScaleMidi(activeTonicPitchClass, scaleName, baseOctaveMidi: 60);
    activeSelectionLabel = '$activeKeyName $scaleName';
    if (playPreview) {
      audio.playSequence(activeMidiNotes, tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem, stepMs: 200);
    }
    notifyListeners();
  }

  void selectChord(int rootPc, String quality, {int? inversion, String? customLabel, bool playPreview = true}) {
    selectedChordQuality = quality;
    if (inversion != null) selectedChordInversion = inversion;
    activeMidiNotes = MusicTheory.buildChordMidi(
      rootPc,
      quality,
      baseOctaveMidi: 48,
      inversion: selectedChordInversion,
    );
    final rootName = preferFlats ? MusicTheory.noteNamesFlat[rootPc % 12] : MusicTheory.noteNamesSharp[rootPc % 12];
    activeSelectionLabel = customLabel ?? '$rootName$quality (Inv. $selectedChordInversion)';
    if (playPreview) {
      audio.playMidiNotes(activeMidiNotes, tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem);
    }
    notifyListeners();
  }

  void setCustomActiveNotes(List<int> notes, String label, {bool playAudio = true, String timbre = 'piano'}) {
    activeMidiNotes = notes;
    activeSelectionLabel = label;
    if (playAudio && notes.isNotEmpty) {
      audio.playMidiNotes(notes, tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem, timbre: timbre);
    }
    notifyListeners();
  }

  void setCagedShape(String shape) {
    selectedCagedShape = shape;
    notifyListeners();
  }

  void setFretZone(String zone) {
    selectedFretZone = zone;
    notifyListeners();
  }

  void setClef(ClefType clef) {
    selectedClef = clef;
    notifyListeners();
  }

  void toggleLookAheadMask() {
    lookAheadHideActiveMeasure = !lookAheadHideActiveMeasure;
    notifyListeners();
  }

  Future<void> toggleDrone() async {
    await audio.toggleDrone(tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem, dbGain: -22.0);
    notifyListeners();
  }

  Future<void> playActiveContext() async {
    switch (auditoryContext) {
      case ContextAuditoryMode.cadence:
        await audio.playPreparatoryCadence(tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem);
        break;
      case ContextAuditoryMode.anchorC:
        await audio.playMidiNotes([60], tonicPitchClass: 0, tuning: tuningSystem, durationMs: 800);
        break;
      case ContextAuditoryMode.drone22:
        await audio.startDrone(tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem, dbGain: -22.0);
        notifyListeners();
        break;
      case ContextAuditoryMode.solo:
        break;
    }
  }

  void _refreshSynchronizedVisualizers({required bool playAudio}) {
    activeMidiNotes = MusicTheory.buildChordMidi(
      activeTonicPitchClass,
      selectedChordQuality,
      baseOctaveMidi: 48,
      inversion: selectedChordInversion,
    );
    activeSelectionLabel = '$activeKeyName$selectedChordQuality • Relativo: $activeRelativeMinorName';
    if (playAudio) {
      audio.playMidiNotes(activeMidiNotes, tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem);
    }
  }

  /// Motor Bayesiano 75%–80% + Storage-Scaled Decay
  double computeRetention(double daysElapsed, double halfLifeDays) {
    if (daysElapsed <= 0) return 1.0;
    return math.pow(2.0, -daysElapsed / math.max(1.0, halfLifeDays)).toDouble().clamp(0.05, 1.0);
  }

  double _predictSuccess(double mastery, double difficulty) {
    final delta = mastery - difficulty;
    return 1.0 / (1.0 + math.exp(-4.2 * (delta + 0.25)));
  }

  static const List<String> _orderedCurriculumIds = [
    'C_T0_HARMONICS',
    'C_T0_ERGONOMICS',
    'C_T1_AUDIATION',
    'C_T1_VOCAL_DRILLS',
    'C_T3_RHYTHM_METER',
    'C_T2_MULTICLEF',
    'C_T2_CAGED_BRIDGE',
    'C_T4_SCALES_KEYS',
    'C_T4_INTERVALS_MODES',
    'C_T5_CHORDS_VOICINGS',
    'C_T6_FUNCTIONAL_SURGERY',
    'C_T7_CHORD_SCALE_DAW',
  ];

  String get nextRecommendedConceptId {
    for (final cid in _orderedCurriculumIds) {
      final m = progressMap[cid]?.masteryProbability ?? 0.0;
      if (m < 0.75) return cid;
    }
    return _orderedCurriculumIds.last;
  }

  int _orderRank(String conceptId) {
    final idx = _orderedCurriculumIds.indexOf(conceptId);
    return idx >= 0 ? idx : 99;
  }

  AdaptiveQuestion _pickOptimalQuestion({String? forceConceptId}) {
    final pool = forceConceptId != null
        ? CurriculumData.questions.where((q) => q.conceptId == forceConceptId).toList()
        : CurriculumData.questions;
    if (pool.isNotEmpty && forceConceptId != null) {
      return pool.first;
    }

    // Orden progresivo de básico a avanzado: prioriza el nivel más básico aún no dominado (< 75%)
    final sorted = [...CurriculumData.questions]
      ..sort((a, b) => _orderRank(a.conceptId).compareTo(_orderRank(b.conceptId)));

    final unmastered = sorted.where((q) {
      final p = progressMap[q.conceptId]?.masteryProbability ?? 0.35;
      return p < 0.75;
    }).toList();

    if (unmastered.isNotEmpty) {
      return unmastered.first;
    }

    // Si todos superan 75%, elige el más cercano a la zona bayesiana óptima (75% - 80%)
    const targetSuccess = 0.775;
    AdaptiveQuestion best = sorted.first;
    double bestDist = double.infinity;
    for (final q in sorted) {
      final p = progressMap[q.conceptId]?.masteryProbability ?? 0.40;
      final dist = (_predictSuccess(p, q.difficulty) - targetSuccess).abs();
      if (dist < bestDist) {
        bestDist = dist;
        best = q;
      }
    }
    return best;
  }

  void startPracticeForConcept(String conceptId) {
    selectedConceptId = conceptId;
    lastFeedback = null;
    currentQuestion = _pickOptimalQuestion(forceConceptId: conceptId);
    activeTabIndex = 1;
    notifyListeners();
  }

  void loadNextAdaptiveQuestion() {
    lastFeedback = null;
    final sorted = [...CurriculumData.questions]
      ..sort((a, b) => _orderRank(a.conceptId).compareTo(_orderRank(b.conceptId)));
    final currentIdx = sorted.indexWhere((q) => q.id == currentQuestion?.id);
    // Avanza ordenadamente al siguiente paso de básico -> avanzado
    final nextIdx = currentIdx >= 0 ? (currentIdx + 1) % sorted.length : 0;
    currentQuestion = sorted[nextIdx];
    selectedConceptId = currentQuestion!.conceptId;
    notifyListeners();
  }

  Future<void> playCurrentQuestionStimulus() async {
    final q = currentQuestion;
    if (q == null) return;
    if (q.usePreparatoryCadence && auditoryContext == ContextAuditoryMode.cadence) {
      await audio.playPreparatoryCadence(tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem);
    }
    // Rota el estímulo según el Multiplicador Tonal (tonalidad elegida en el Círculo de Quintas)
    final transposed = q.audioStimulusMidi.map((m) => m + activeTonicPitchClass).toList();
    if (q.playAsChord) {
      await audio.playMidiNotes(transposed, tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem, durationMs: 1100);
    } else {
      await audio.playSequence(transposed, tonicPitchClass: activeTonicPitchClass, tuning: tuningSystem, stepMs: 280);
    }
  }

  void submitAnswer(AnswerOption option) {
    final q = currentQuestion;
    if (q == null) return;
    final state = progressMap[q.conceptId]!;
    final now = DateTime.now();
    final daysElapsed = now.difference(state.lastPracticedAt).inSeconds / 86400.0;
    final retention = computeRetention(daysElapsed, state.halfLifeDays);
    final prior = (state.masteryProbability * (0.35 + 0.65 * retention)).clamp(0.05, 0.96);

    final pSlip = (0.08 + q.difficulty * 0.14).clamp(0.08, 0.25);
    final pGuess = (0.28 - q.difficulty * 0.15).clamp(0.10, 0.30);
    const pLearn = 0.14;

    final double posterior;
    if (option.isCorrect) {
      final num = prior * (1.0 - pSlip);
      posterior = num / math.max(1e-6, num + (1.0 - prior) * pGuess);
    } else {
      final num = prior * pSlip;
      posterior = num / math.max(1e-6, num + (1.0 - prior) * (1.0 - pGuess));
    }

    final newMastery =
        (posterior + (1.0 - posterior) * (option.isCorrect ? pLearn : pLearn * 0.25)).clamp(0.05, 0.98);
    final totalTrials = state.totalTrials + 1;
    final correctTrials = state.correctTrials + (option.isCorrect ? 1 : 0);
    final consecutiveMisses = option.isCorrect ? 0 : state.consecutiveMisses + 1;

    final spacingBonus = option.isCorrect ? 1.0 + (1.0 - retention) * 0.65 : 0.88;
    final newStorage = (state.storageStrength * spacingBonus).clamp(0.7, 6.0);
    final newHalfLife = correctTrials <= 0
        ? 7.0
        : double.parse((7.0 * newStorage * math.pow(1.0 + correctTrials * 0.28, 1.65)).toStringAsFixed(1));

    final daysUntilNext = math.max(option.isCorrect ? 1.0 : 0.25, -newHalfLife * (math.log(0.78) / math.ln2));
    final keys = {...state.keysMastered};
    if (option.isCorrect) keys.add(activeKeyName);

    final updated = state.copyWith(
      masteryProbability: double.parse(newMastery.toStringAsFixed(3)),
      storageStrength: double.parse(newStorage.toStringAsFixed(2)),
      halfLifeDays: newHalfLife,
      totalTrials: totalTrials,
      correctTrials: correctTrials,
      consecutiveMisses: consecutiveMisses,
      earSingingDone: state.earSingingDone || (option.isCorrect && q.competency == CompetencyType.earSinging),
      chunkReadingDone: state.chunkReadingDone || (option.isCorrect && q.competency == CompetencyType.chunkReading),
      repertoireAnalysisDone:
          state.repertoireAnalysisDone || (option.isCorrect && q.competency == CompetencyType.repertoireAnalysis),
      instrumentalPracticeDone:
          state.instrumentalPracticeDone || (option.isCorrect && q.competency == CompetencyType.instrumentalPractice),
      keysMastered: keys.toList(),
      lastPracticedAt: now,
      nextReviewAt: now.add(Duration(hours: (daysUntilNext * 24).round())),
    );
    progressMap[q.conceptId] = updated;

    sessionTrials++;
    if (option.isCorrect) sessionCorrect++;

    // Ruta remedial automática ante fallos repetidos o error específico
    ConceptEdge? remedialEdge;
    for (final e in CurriculumData.edges) {
      if (e.sourceId == q.conceptId && e.role == ConceptEdgeRole.remedial) {
        remedialEdge = e;
        break;
      }
    }
    final triggerRemedial = !option.isCorrect && (consecutiveMisses >= 2 || option.remedialConceptId != null);

    if (sessionCorrect >= 3) {
      _unlockAchievement('BAYESIAN_FLOW_ZONE');
    }
    if (keys.length >= 3) {
      _unlockAchievement('TONAL_MULTIPLIER_3');
    }

    lastFeedback = AttemptFeedback(
      isCorrect: option.isCorrect,
      explanationEs: option.explanationEs,
      graphHintEs: q.graphHintEs,
      remedialConceptId: triggerRemedial ? (option.remedialConceptId ?? remedialEdge?.targetId) : null,
      remedialReasonEs: triggerRemedial ? remedialEdge?.explanationEs : null,
      masteryBefore: state.masteryProbability,
      masteryAfter: updated.masteryProbability,
      halfLifeDays: updated.halfLifeDays,
      inOptimalZone: updated.masteryProbability >= 0.75 && updated.masteryProbability <= 0.80,
    );

    _saveToLocalStorage();
    syncWithBackend();
    notifyListeners();
  }

  /// Diagnóstico Vocal Automático (Tolerancia ±50c acierto, ±25c precisión, octava equivalente)
  VocalDiagnosisResult diagnoseVocalDeviation({
    required double avgCents,
    required double startCents,
    required double endCents,
    required bool isOctaveEquivalent,
  }) {
    if (isOctaveEquivalent && avgCents.abs() <= 50) {
      return VocalDiagnosisResult(
        code: 'octave_equivalent',
        labelEs: 'Octava equivocada (validada como acierto)',
        correctionEs: 'Octava equivalente aceptada automáticamente para evitar tensión vocal fuera de tesitura.',
        centsDeviation: avgCents,
        isPass: true,
        isPrecise: avgCents.abs() <= 25,
      );
    }
    if (startCents < -35 && endCents.abs() <= 25) {
      return VocalDiagnosisResult(
        code: 'scooping',
        labelEs: 'Arrastre inicial (Scooping)',
        correctionEs: 'Activa el drill "Silent first" e inicia la emisión desde un hum centrado.',
        centsDeviation: avgCents,
        isPass: avgCents.abs() <= 50,
        isPrecise: false,
      );
    }
    if (startCents.abs() <= 20 && endCents.abs() > 30) {
      return VocalDiagnosisResult(
        code: 'drift',
        labelEs: 'Deriva en notas largas',
        correctionEs: 'Sostén notas de 4 a 8 tiempos frente a la línea visual manteniendo apoyo elástico.',
        centsDeviation: avgCents,
        isPass: avgCents.abs() <= 50,
        isPrecise: false,
      );
    }
    if (avgCents < -25) {
      return VocalDiagnosisResult(
        code: 'flat',
        labelEs: 'Siempre bajo (Flat)',
        correctionEs: 'Estabiliza el flujo de aire, usa una vocal más brillante y apunta la nota desde arriba.',
        centsDeviation: avgCents,
        isPass: avgCents.abs() <= 50,
        isPrecise: false,
      );
    }
    if (avgCents > 25) {
      return VocalDiagnosisResult(
        code: 'sharp',
        labelEs: 'Siempre alto (Sharp)',
        correctionEs: 'Baja al 70% de volumen, relaja la mandíbula y libera presión subglótica.',
        centsDeviation: avgCents,
        isPass: avgCents.abs() <= 50,
        isPrecise: false,
      );
    }
    return VocalDiagnosisResult(
      code: 'optimal',
      labelEs: 'Afinación Precisa (≤ 25 cents)',
      correctionEs: 'Centro tonal excelente sobre el drone. Avanza a la siguiente tonalidad del multiplicador.',
      centsDeviation: avgCents,
      isPass: true,
      isPrecise: true,
    );
  }

  void _unlockAchievement(String code) {
    if (!unlockedAchievementCodes.contains(code)) {
      unlockedAchievementCodes.add(code);
    }
  }

  /// Sincronización Offline-First opcional con el backend Node.js + PostgreSQL
  Future<void> syncWithBackend() async {
    try {
      final baseUrl = kIsWeb ? Uri.base.origin : 'http://10.0.2.2:8080';
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/sync'),
            headers: {
              'Content-Type': 'application/json',
              'x-user-id': displayName.toLowerCase().replaceAll(' ', '-'),
            },
            body: jsonEncode({
              'profile': {
                'displayName': displayName,
                'primaryInstrument': primaryInstrument,
                'preferredTuning': tuningSystem.code,
                'preferredContext': auditoryContext.code,
                'onboardingCompleted': onboardingCompleted,
                'diagnosticEarScore': diagnosticEarScore,
                'diagnosticMotorScore': diagnosticMotorScore,
                'diagnosticTheoryScore': diagnosticTheoryScore,
                'clientUpdatedAt': DateTime.now().toIso8601String(),
              },
              'progressList': progressMap.values.map((p) => p.toJson()).toList(),
            }),
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        lastSyncedAt = DateTime.now();
        syncStatus = 'Sincronizado (Offline-First)';
        notifyListeners();
      }
    } catch (_) {
      syncStatus = 'Modo Offline-First local (sin red)';
      notifyListeners();
    }
  }
}
