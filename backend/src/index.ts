import express, { Request, Response } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import path from 'node:path';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';
import { EcosystemRepository } from './db/repository.js';
import {
  selectOptimalQuestion,
  updateBayesianProgress,
  ConceptProgressState,
} from './services/bayesianEngine.js';
import {
  CONCEPT_EDGES_SEED,
  QUESTIONS_SEED,
} from './data/curriculumSeed.js';
import {
  ExportNoteEvent,
  generateMidiBuffer,
  generateMusicXml,
} from './services/musicExport.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

export function createApp() {
  const app = express();
  const repo = new EcosystemRepository();

  app.use(
    helmet({
      contentSecurityPolicy: false,
      crossOriginEmbedderPolicy: false,
    })
  );
  app.use(cors());
  app.use(express.json({ limit: '2mb' }));

  const apiLimiter = rateLimit({
    windowMs: 60 * 1000,
    max: 180,
    standardHeaders: true,
    legacyHeaders: false,
  });
  app.use('/api', apiLimiter);

  const getUserId = (req: Request): string => {
    const headerUser = req.header('x-user-id');
    return headerUser && headerUser.trim().length > 0 ? headerUser.trim() : 'default-tablet-user';
  };

  app.get('/api/health', (_req: Request, res: Response) => {
    res.json({
      status: 'ok',
      service: 'ecosistema-musical-api',
      storageMode: repo.mode,
      timestamp: new Date().toISOString(),
    });
  });

  app.get('/api/curriculum/graph', async (req: Request, res: Response) => {
    const userId = getUserId(req);
    const graph = await repo.getCurriculumGraph();
    const progress = repo.getUserProgressMap(userId);
    const profile = repo.getOrCreateProfile(userId);
    const achievements = repo.getAchievements(userId);

    res.json({
      ...graph,
      profile,
      progress,
      achievements,
    });
  });

  app.post('/api/onboarding', (req: Request, res: Response) => {
    const userId = getUserId(req);
    const {
      displayName,
      primaryInstrument,
      vocalRangeLow,
      vocalRangeHigh,
      preferredTuning,
      preferredContext,
      diagnosticEarScore,
      diagnosticMotorScore,
      diagnosticTheoryScore,
    } = req.body ?? {};

    const profile = repo.upsertProfileWithTimestamp({
      userId,
      displayName: displayName || 'Músico Explorador',
      primaryInstrument: primaryInstrument || 'guitar',
      vocalRangeLow: vocalRangeLow || 'C3',
      vocalRangeHigh: vocalRangeHigh || 'G3',
      preferredTuning: preferredTuning || '12-TET',
      preferredContext: preferredContext || 'cadence_I_IV_V_I',
      onboardingCompleted: true,
      diagnosticEarScore: Number(diagnosticEarScore ?? 0.5),
      diagnosticMotorScore: Number(diagnosticMotorScore ?? 0.5),
      diagnosticTheoryScore: Number(diagnosticTheoryScore ?? 0.35),
      clientUpdatedAt: new Date().toISOString(),
    });

    // Calibra priors bayesianos iniciales según diagnóstico
    const progress = repo.getUserProgressMap(userId);
    for (const key of Object.keys(progress)) {
      const p = progress[key];
      if (key.startsWith('C_T0') || key.startsWith('C_T1')) {
        p.masteryProbability = Number(Math.max(0.2, Math.min(0.85, profile.diagnosticEarScore)).toFixed(3));
      } else {
        p.masteryProbability = Number(
          Math.max(0.15, Math.min(0.8, profile.diagnosticTheoryScore)).toFixed(3)
        );
      }
      repo.saveConceptProgress(userId, p);
    }

    const achievements = repo.unlockAchievement(userId, {
      code: 'SOUND_BEFORE_SIGHT_INIT',
      octalysisDrive: 'meaning',
      titleEs: 'Oído Antes que Símbolo',
      descriptionEs: 'Completaste el diagnóstico inicial separando percepción auditiva y técnica.',
      unlockedAt: new Date().toISOString(),
    });

    res.json({ profile, progress, achievements });
  });

  app.get('/api/session/next', (req: Request, res: Response) => {
    const userId = getUserId(req);
    const conceptFilter = req.query.conceptId as string | undefined;
    const progressMap = repo.getUserProgressMap(userId);
    const masteryByConcept: Record<string, number> = {};
    for (const [k, v] of Object.entries(progressMap)) {
      masteryByConcept[k] = v.masteryProbability;
    }

    const candidates = conceptFilter
      ? QUESTIONS_SEED.filter((q) => q.conceptId === conceptFilter)
      : QUESTIONS_SEED;

    const chosen = selectOptimalQuestion(candidates.length > 0 ? candidates : QUESTIONS_SEED, masteryByConcept);
    res.json({
      question: chosen,
      optimalZone: { min: 0.75, max: 0.80 },
      progress: chosen ? progressMap[chosen.conceptId] : null,
    });
  });

  app.post('/api/attempts', (req: Request, res: Response) => {
    const userId = getUserId(req);
    const { questionId, answerId, tonalKey } = req.body ?? {};
    const question = QUESTIONS_SEED.find((q) => q.id === questionId);
    if (!question) {
      res.status(404).json({ error: 'Pregunta no encontrada' });
      return;
    }
    const answer = question.answers.find((a) => a.id === answerId);
    if (!answer) {
      res.status(404).json({ error: 'Respuesta no encontrada' });
      return;
    }

    const progressMap = repo.getUserProgressMap(userId);
    const current = progressMap[question.conceptId];
    const result = updateBayesianProgress(
      current,
      answer.isCorrect,
      question.difficulty,
      new Date(),
      question.competency,
      tonalKey || question.tonalKey
    );

    repo.saveConceptProgress(userId, result.updated);

    // Conexiones del grafo para retroalimentación explicativa
    const relatedEdges = CONCEPT_EDGES_SEED.filter(
      (e) => e.sourceConceptId === question.conceptId || e.targetConceptId === question.conceptId
    );
    const remedialEdge = CONCEPT_EDGES_SEED.find(
      (e) => e.sourceConceptId === question.conceptId && e.edgeRole === 'remedial'
    );

    let achievements = repo.getAchievements(userId);
    if (result.updated.correctTrials >= 3) {
      achievements = repo.unlockAchievement(userId, {
        code: 'BAYESIAN_FLOW_ZONE',
        octalysisDrive: 'accomplishment',
        titleEs: 'Zona Óptima 75–80%',
        descriptionEs: 'Mantuviste precisión sin fatiga auditiva expandiendo tu vida media de memoria.',
        unlockedAt: new Date().toISOString(),
      });
    }

    res.json({
      isCorrect: answer.isCorrect,
      explanationEs: answer.explanationEs,
      graphHintEs: question.graphHintEs,
      remedialConceptId: result.shouldTriggerRemedial
        ? answer.remedialConceptId ?? remedialEdge?.targetConceptId ?? null
        : null,
      remedialReasonEs: result.shouldTriggerRemedial ? remedialEdge?.explanationEs ?? null : null,
      relatedEdges,
      bayesian: result,
      achievements,
    });
  });

  /**
   * Sincronización Offline-First con resolución de conflictos por marca de tiempo
   */
  app.post('/api/sync', (req: Request, res: Response) => {
    const userId = getUserId(req);
    const { profile, progressList, sessions } = req.body ?? {};

    const syncedProfile = profile
      ? repo.upsertProfileWithTimestamp({ ...profile, userId })
      : repo.getOrCreateProfile(userId);

    const syncProgress = Array.isArray(progressList)
      ? repo.mergeProgressRecords(userId, progressList as ConceptProgressState[])
      : { merged: repo.getUserProgressMap(userId), appliedCount: 0, conflictsResolved: 0 };

    if (Array.isArray(sessions)) {
      for (const s of sessions) {
        repo.recordSession({ ...s, userId });
      }
    }

    res.json({
      status: 'synced',
      serverTimestamp: new Date().toISOString(),
      profile: syncedProfile,
      progress: syncProgress.merged,
      appliedCount: syncProgress.appliedCount,
      conflictsResolved: syncProgress.conflictsResolved,
      achievements: repo.getAchievements(userId),
    });
  });

  /**
   * Diagnóstico Vocal Automático por Micrófono (Fase 2 — Tolerancia 50c / 25c + Octava)
   */
  app.post('/api/vocal/diagnose', (req: Request, res: Response) => {
    const { targetMidi, detectedMidi, centsHistory } = req.body ?? {};
    const samples: number[] = Array.isArray(centsHistory) ? centsHistory.map(Number) : [0];
    const avgCents = samples.reduce((a, b) => a + b, 0) / Math.max(1, samples.length);
    const startCents = samples[0] ?? 0;
    const endCents = samples[samples.length - 1] ?? 0;

    // Valida octavas equivalentes
    const targetPc = ((Number(targetMidi ?? 60) % 12) + 12) % 12;
    const detectedPc = ((Math.round(Number(detectedMidi ?? 60)) % 12) + 12) % 12;
    const octaveDiff = Math.abs(Math.round(Number(detectedMidi ?? 60)) - Number(targetMidi ?? 60));

    let diagnosis = 'optimal';
    let labelEs = 'Afinación Precisa (≤ 25 cents)';
    let remedialActionEs = 'Excelente centro tonal. Continúa al siguiente patrón vocal.';
    let isPass = Math.abs(avgCents) <= 50;

    if (octaveDiff >= 12 && targetPc === detectedPc && Math.abs(avgCents) <= 50) {
      diagnosis = 'octave_equivalent';
      labelEs = 'Octava equivocada (validada automáticamente)';
      remedialActionEs =
        'Octava equivalente aceptada como acierto para proteger tu tesitura sin tensión.';
      isPass = true;
    } else if (startCents < -35 && Math.abs(endCents) <= 25) {
      diagnosis = 'scooping';
      labelEs = 'Arrastre inicial (Scooping)';
      remedialActionEs =
        'Activa el ejercicio "Silent first" e inicia desde un hum centrado antes de abrir la vocal.';
    } else if (Math.abs(startCents) <= 20 && Math.abs(endCents) > 30) {
      diagnosis = 'drift';
      labelEs = 'Deriva en notas largas';
      remedialActionEs =
        'Sostén notas de 4 a 8 tiempos frente a la línea visual en vivo manteniendo el apoyo constante.';
    } else if (avgCents < -25) {
      diagnosis = 'flat';
      labelEs = 'Siempre bajo (Flat)';
      remedialActionEs =
        'Aumenta el flujo de aire estable, usa una vocal más brillante y apunta la nota desde arriba.';
    } else if (avgCents > 25) {
      diagnosis = 'sharp';
      labelEs = 'Siempre alto (Sharp)';
      remedialActionEs = 'Baja al 70% de volumen, suelta la mandíbula y reduce la presión laríngea.';
    }

    res.json({
      isPass,
      isPrecise: Math.abs(avgCents) <= 25,
      avgCents: Number(avgCents.toFixed(1)),
      diagnosis,
      labelEs,
      remedialActionEs,
    });
  });

  /**
   * Exportación directa en MusicXML 4.0 y MIDI (.mid)
   */
  app.post('/api/export/musicxml', (req: Request, res: Response) => {
    const { title = 'Arreglo Ecosistema Musical', bpm = 108, fifths = 0, events = [] } = req.body ?? {};
    const xml = generateMusicXml(String(title), Number(bpm), Number(fifths), events as ExportNoteEvent[]);
    res.setHeader('Content-Type', 'application/vnd.recordare.musicxml+xml; charset=utf-8');
    res.setHeader('Content-Disposition', 'attachment; filename="ecosistema_arreglo.musicxml"');
    res.send(xml);
  });

  app.post('/api/export/midi', (req: Request, res: Response) => {
    const { bpm = 108, events = [] } = req.body ?? {};
    const buf = generateMidiBuffer(Number(bpm), events as ExportNoteEvent[]);
    res.setHeader('Content-Type', 'audio/midi');
    res.setHeader('Content-Disposition', 'attachment; filename="ecosistema_arreglo.mid"');
    res.send(buf);
  });

  // Descarga directa del APK firmado para Android Tablet
  app.get('/download/ecosistema-musical.apk', (_req: Request, res: Response) => {
    const apkPath = path.resolve(__dirname, '../../ecosistema-musical-v1.0.0.apk');
    if (!fs.existsSync(apkPath)) {
      res.status(404).json({ error: 'APK no encontrado' });
      return;
    }
    res.setHeader('Content-Type', 'application/vnd.android.package-archive');
    res.setHeader('Content-Disposition', 'attachment; filename="ecosistema-musical-v1.0.0.apk"');
    res.sendFile(apkPath);
  });

  // Servir build de Flutter Web si existe (permite preview web instantáneo desde el mismo servidor)
  const flutterWebDir = path.resolve(__dirname, '../../flutter_app/build/web');
  if (fs.existsSync(flutterWebDir)) {
    app.use(express.static(flutterWebDir));
    app.get('*', (_req: Request, res: Response) => {
      res.sendFile(path.join(flutterWebDir, 'index.html'));
    });
  } else {
    app.get('/', (_req: Request, res: Response) => {
      res.json({
        name: 'Ecosistema Exponencial de Teoría Musical y Armonía Moderna',
        message: 'API activa. Ejecuta `npm run build:flutter:web` para servir la interfaz web interactiva.',
        endpoints: [
          'GET /api/health',
          'GET /api/curriculum/graph',
          'POST /api/onboarding',
          'GET /api/session/next',
          'POST /api/attempts',
          'POST /api/sync',
          'POST /api/vocal/diagnose',
          'POST /api/export/musicxml',
          'POST /api/export/midi',
        ],
      });
    });
  }

  return app;
}

const isMain = process.argv[1] && path.resolve(process.argv[1]) === path.resolve(__filename);
if (isMain) {
  const port = Number(process.env.PORT ?? 8080);
  const host = process.env.K_SERVICE ? '0.0.0.0' : '127.0.0.1';
  const app = createApp();
  app.listen(port, host, () => {
    console.log(`Ecosistema Musical API listening on http://localhost:${port}`);
  });
}
