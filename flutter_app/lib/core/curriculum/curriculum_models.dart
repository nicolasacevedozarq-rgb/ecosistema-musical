import 'package:material_ui/material_ui.dart';

enum ConceptEdgeRole {
  prerequisite('Prerequisito estricto', Color(0xFF0F766E)),
  lateral('Conexión lateral / relativa', Color(0xFF0284C7)),
  instrumentBridge('Puente instrumental', Color(0xFF7C3AED)),
  remedial('Ruta remedial automática', Color(0xFFD97706));

  final String labelEs;
  final Color color;
  const ConceptEdgeRole(this.labelEs, this.color);
}

enum CompetencyType {
  earSinging('Oído Interno y Canto'),
  chunkReading('Lectura por Bloques'),
  repertoireAnalysis('Análisis sobre Referentes'),
  instrumentalPractice('Práctica Instrumental / Combo');

  final String labelEs;
  const CompetencyType(this.labelEs);
}

class TerritoryCourse {
  final String id;
  final String code;
  final String title;
  final String subtitle;
  final String description;
  final List<String> pedagogyFocus;
  final Color color;

  const TerritoryCourse({
    required this.id,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.pedagogyFocus,
    required this.color,
  });
}

class ConceptNode {
  final String id;
  final String courseId;
  final String title;
  final String conceptWhat;
  final String conceptPractice;
  final int difficultyTier;
  final double graphX;
  final double graphY;

  const ConceptNode({
    required this.id,
    required this.courseId,
    required this.title,
    required this.conceptWhat,
    required this.conceptPractice,
    required this.difficultyTier,
    required this.graphX,
    required this.graphY,
  });
}

class ConceptEdge {
  final String sourceId;
  final String targetId;
  final ConceptEdgeRole role;
  final String explanationEs;

  const ConceptEdge({
    required this.sourceId,
    required this.targetId,
    required this.role,
    required this.explanationEs,
  });
}

class AnswerOption {
  final String id;
  final String labelEs;
  final bool isCorrect;
  final String explanationEs;
  final String? remedialConceptId;

  const AnswerOption({
    required this.id,
    required this.labelEs,
    required this.isCorrect,
    required this.explanationEs,
    this.remedialConceptId,
  });
}

class AdaptiveQuestion {
  final String id;
  final String conceptId;
  final String gameMode;
  final CompetencyType competency;
  final String promptEs;
  final String soundBeforeSightInstruction;
  final String graphHintEs;
  final double difficulty;
  final List<int> audioStimulusMidi;
  final bool playAsChord;
  final bool usePreparatoryCadence;
  final List<AnswerOption> answers;

  const AdaptiveQuestion({
    required this.id,
    required this.conceptId,
    required this.gameMode,
    required this.competency,
    required this.promptEs,
    required this.soundBeforeSightInstruction,
    required this.graphHintEs,
    required this.difficulty,
    required this.audioStimulusMidi,
    this.playAsChord = false,
    this.usePreparatoryCadence = true,
    required this.answers,
  });
}

class ConceptProgress {
  final String conceptId;
  final double masteryProbability;
  final double storageStrength;
  final double halfLifeDays;
  final int totalTrials;
  final int correctTrials;
  final int consecutiveMisses;
  final bool earSingingDone;
  final bool chunkReadingDone;
  final bool repertoireAnalysisDone;
  final bool instrumentalPracticeDone;
  final List<String> keysMastered;
  final DateTime lastPracticedAt;
  final DateTime nextReviewAt;

  const ConceptProgress({
    required this.conceptId,
    required this.masteryProbability,
    required this.storageStrength,
    required this.halfLifeDays,
    required this.totalTrials,
    required this.correctTrials,
    required this.consecutiveMisses,
    required this.earSingingDone,
    required this.chunkReadingDone,
    required this.repertoireAnalysisDone,
    required this.instrumentalPracticeDone,
    required this.keysMastered,
    required this.lastPracticedAt,
    required this.nextReviewAt,
  });

  int get completedCompetencies =>
      (earSingingDone ? 1 : 0) +
      (chunkReadingDone ? 1 : 0) +
      (repertoireAnalysisDone ? 1 : 0) +
      (instrumentalPracticeDone ? 1 : 0);

  ConceptProgress copyWith({
    double? masteryProbability,
    double? storageStrength,
    double? halfLifeDays,
    int? totalTrials,
    int? correctTrials,
    int? consecutiveMisses,
    bool? earSingingDone,
    bool? chunkReadingDone,
    bool? repertoireAnalysisDone,
    bool? instrumentalPracticeDone,
    List<String>? keysMastered,
    DateTime? lastPracticedAt,
    DateTime? nextReviewAt,
  }) {
    return ConceptProgress(
      conceptId: conceptId,
      masteryProbability: masteryProbability ?? this.masteryProbability,
      storageStrength: storageStrength ?? this.storageStrength,
      halfLifeDays: halfLifeDays ?? this.halfLifeDays,
      totalTrials: totalTrials ?? this.totalTrials,
      correctTrials: correctTrials ?? this.correctTrials,
      consecutiveMisses: consecutiveMisses ?? this.consecutiveMisses,
      earSingingDone: earSingingDone ?? this.earSingingDone,
      chunkReadingDone: chunkReadingDone ?? this.chunkReadingDone,
      repertoireAnalysisDone: repertoireAnalysisDone ?? this.repertoireAnalysisDone,
      instrumentalPracticeDone: instrumentalPracticeDone ?? this.instrumentalPracticeDone,
      keysMastered: keysMastered ?? this.keysMastered,
      lastPracticedAt: lastPracticedAt ?? this.lastPracticedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'conceptId': conceptId,
        'masteryProbability': masteryProbability,
        'storageStrength': storageStrength,
        'halfLifeDays': halfLifeDays,
        'totalTrials': totalTrials,
        'correctTrials': correctTrials,
        'consecutiveMisses': consecutiveMisses,
        'earSingingDone': earSingingDone,
        'chunkReadingDone': chunkReadingDone,
        'repertoireAnalysisDone': repertoireAnalysisDone,
        'instrumentalPracticeDone': instrumentalPracticeDone,
        'keysMastered': keysMastered,
        'lastPracticedAt': lastPracticedAt.toIso8601String(),
        'nextReviewAt': nextReviewAt.toIso8601String(),
        'clientUpdatedAt': lastPracticedAt.toIso8601String(),
      };

  factory ConceptProgress.fromJson(Map<String, dynamic> json) => ConceptProgress(
        conceptId: json['conceptId'] as String,
        masteryProbability: (json['masteryProbability'] as num).toDouble(),
        storageStrength: (json['storageStrength'] as num).toDouble(),
        halfLifeDays: (json['halfLifeDays'] as num).toDouble(),
        totalTrials: (json['totalTrials'] as num).toInt(),
        correctTrials: (json['correctTrials'] as num).toInt(),
        consecutiveMisses: (json['consecutiveMisses'] as num).toInt(),
        earSingingDone: json['earSingingDone'] as bool? ?? false,
        chunkReadingDone: json['chunkReadingDone'] as bool? ?? false,
        repertoireAnalysisDone: json['repertoireAnalysisDone'] as bool? ?? false,
        instrumentalPracticeDone: json['instrumentalPracticeDone'] as bool? ?? false,
        keysMastered: List<String>.from(json['keysMastered'] as List? ?? const []),
        lastPracticedAt: DateTime.tryParse(json['lastPracticedAt'] as String? ?? '') ?? DateTime.now(),
        nextReviewAt: DateTime.tryParse(json['nextReviewAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class SurgeryChordBar {
  final String symbol;
  final String roman;
  final String functionTag;
  final String arrowToNext; // 'solid_p5', 'dashed_tritone', 'bracket_ii', 'none'
  final String scaleGreen;
  final List<String> tensionsGreen;
  final List<String> avoidRed;
  final List<int> midiVoicing;
  final String analysisNoteEs;

  const SurgeryChordBar({
    required this.symbol,
    required this.roman,
    required this.functionTag,
    required this.arrowToNext,
    required this.scaleGreen,
    required this.tensionsGreen,
    required this.avoidRed,
    required this.midiVoicing,
    required this.analysisNoteEs,
  });
}

class RepertoireLeadSheet {
  final String id;
  final String title;
  final String genre;
  final String tonalKey;
  final int bpm;
  final String styleElementNote; // yeites, reefs, patterns
  final List<SurgeryChordBar> bars;

  const RepertoireLeadSheet({
    required this.id,
    required this.title,
    required this.genre,
    required this.tonalKey,
    required this.bpm,
    required this.styleElementNote,
    required this.bars,
  });
}

class VocalDrillSpec {
  final String id;
  final String name;
  final String subtitleEs;
  final String instructionEs;
  final List<int> targetMidiPattern;
  final String targetedIssue;

  const VocalDrillSpec({
    required this.id,
    required this.name,
    required this.subtitleEs,
    required this.instructionEs,
    required this.targetMidiPattern,
    required this.targetedIssue,
  });
}
