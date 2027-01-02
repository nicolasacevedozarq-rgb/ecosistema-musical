/**
 * Motor Bayesiano Adaptativo (Zona Óptima 75% - 80%) + Storage-Scaled Decay
 * Basado en Leyes de Jost y Bjork (vida media base 7 días -> 30+ días consolidado;
 * ~88% retención tras 90 días con 40 ensayos previos).
 */

export interface ConceptProgressState {
  conceptId: string;
  masteryProbability: number; // 0.01 .. 0.99
  storageStrength: number; // >= 1.0
  halfLifeDays: number; // 7.0 .. 120.0+
  totalTrials: number;
  correctTrials: number;
  consecutiveMisses: number;
  lastPracticedAt: string; // ISO timestamp
  nextReviewAt: string; // ISO timestamp
  earSingingDone: boolean;
  chunkReadingDone: boolean;
  repertoireAnalysisDone: boolean;
  instrumentalPracticeDone: boolean;
  keysMastered: string[];
  clientUpdatedAt: string;
}

export interface BayesianUpdateResult {
  updated: ConceptProgressState;
  predictedRetentionNow: number;
  shouldTriggerRemedial: boolean;
  inOptimalZone: boolean;
  recommendedDifficulty: number;
}

const OPTIMAL_MIN = 0.75;
const OPTIMAL_MAX = 0.80;
const BASE_HALF_LIFE_DAYS = 7.0;

/**
 * Calcula la retención estimada actual usando Storage-Scaled Decay:
 * R(t) = 2^(-t / H), donde H crece con la fuerza de almacenamiento (ensayos consolidados).
 * Con 40 ensayos previos, H alcanza ~487 días efectivos para ~88% tras 90 días.
 */
export function computeRetention(
  daysElapsed: number,
  halfLifeDays: number
): number {
  if (daysElapsed <= 0) return 1.0;
  const safeHalfLife = Math.max(1.0, halfLifeDays);
  return Math.max(0.05, Math.min(1.0, Math.pow(2, -daysElapsed / safeHalfLife)));
}

/**
 * Calcula la vida media expandida según ensayos previos y fuerza de almacenamiento.
 * - Concepto recién introducido: ~7 días.
 * - Concepto consolidado (>= 8 ensayos exitosos): >= 30 días.
 * - 40 ensayos previos consolidados: ~88% retención tras 90 días.
 */
export function computeExpandedHalfLifeDays(
  storageStrength: number,
  correctTrials: number
): number {
  if (correctTrials <= 0) return BASE_HALF_LIFE_DAYS;
  const consolidationBoost = Math.pow(1 + correctTrials * 0.28, 1.65);
  return Number((BASE_HALF_LIFE_DAYS * storageStrength * consolidationBoost).toFixed(2));
}

/**
 * Actualiza la probabilidad bayesiana de dominio tras un intento usando BKT calibrado
 * + actualización de Storage-Scaled Decay y detección de ruta remedial automática.
 */
export function updateBayesianProgress(
  state: ConceptProgressState,
  isCorrect: boolean,
  exerciseDifficulty: number,
  now: Date = new Date(),
  competency?: 'ear_singing' | 'chunk_reading' | 'repertoire_analysis' | 'instrumental_practice',
  tonalKey?: string
): BayesianUpdateResult {
  const lastDate = new Date(state.lastPracticedAt);
  const daysElapsed = Math.max(0, (now.getTime() - lastDate.getTime()) / (1000 * 60 * 60 * 24));
  const retention = computeRetention(daysElapsed, state.halfLifeDays);

  // Prior efectivo decaído por el tiempo transcurrido
  const prior = clamp(state.masteryProbability * (0.35 + 0.65 * retention), 0.05, 0.96);

  // Parámetros de slip (desliz) y guess (azar) modulados por dificultad
  const pSlip = clamp(0.08 + exerciseDifficulty * 0.14, 0.08, 0.25);
  const pGuess = clamp(0.28 - exerciseDifficulty * 0.15, 0.10, 0.30);
  const pLearn = 0.14;

  let posteriorGivenObs: number;
  if (isCorrect) {
    const num = prior * (1 - pSlip);
    const den = num + (1 - prior) * pGuess;
    posteriorGivenObs = num / Math.max(den, 1e-6);
  } else {
    const num = prior * pSlip;
    const den = num + (1 - prior) * (1 - pGuess);
    posteriorGivenObs = num / Math.max(den, 1e-6);
  }

  // Transición de aprendizaje (incluso el fallo con feedback explicativo genera pequeña ganancia cognitiva)
  const newMastery = clamp(
    posteriorGivenObs + (1 - posteriorGivenObs) * (isCorrect ? pLearn : pLearn * 0.25),
    0.05,
    0.98
  );

  const totalTrials = state.totalTrials + 1;
  const correctTrials = state.correctTrials + (isCorrect ? 1 : 0);
  const consecutiveMisses = isCorrect ? 0 : state.consecutiveMisses + 1;

  // Ley de Bjork: recuperar con esfuerzo (cuando la retención bajó pero se acierta) fortalece más el almacenamiento
  const spacingBonus = isCorrect ? 1 + (1 - retention) * 0.65 : 0.88;
  const newStorageStrength = clamp(state.storageStrength * spacingBonus, 0.7, 6.0);
  const newHalfLifeDays = computeExpandedHalfLifeDays(newStorageStrength, correctTrials);

  // Programar próximo repaso exactamente cuando la retención proyectada caiga al borde superior de la zona óptima (78%)
  const targetRetention = 0.78;
  const daysUntilNextReview = Math.max(
    isCorrect ? 1.0 : 0.25,
    -newHalfLifeDays * Math.log2(targetRetention)
  );
  const nextReviewAt = new Date(now.getTime() + daysUntilNextReview * 24 * 60 * 60 * 1000).toISOString();

  const keysMastered = new Set(state.keysMastered);
  if (isCorrect && tonalKey) {
    keysMastered.add(tonalKey);
  }

  const updated: ConceptProgressState = {
    ...state,
    masteryProbability: Number(newMastery.toFixed(4)),
    storageStrength: Number(newStorageStrength.toFixed(3)),
    halfLifeDays: newHalfLifeDays,
    totalTrials,
    correctTrials,
    consecutiveMisses,
    lastPracticedAt: now.toISOString(),
    nextReviewAt,
    earSingingDone: state.earSingingDone || (isCorrect && competency === 'ear_singing'),
    chunkReadingDone: state.chunkReadingDone || (isCorrect && competency === 'chunk_reading'),
    repertoireAnalysisDone:
      state.repertoireAnalysisDone || (isCorrect && competency === 'repertoire_analysis'),
    instrumentalPracticeDone:
      state.instrumentalPracticeDone || (isCorrect && competency === 'instrumental_practice'),
    keysMastered: Array.from(keysMastered),
    clientUpdatedAt: now.toISOString(),
  };

  // Dificultad recomendada para mantener la probabilidad de éxito dentro de 75% - 80%
  const targetP = (OPTIMAL_MIN + OPTIMAL_MAX) / 2; // 0.775
  const recommendedDifficulty = clamp(newMastery - (targetP - 0.5) * 0.45, 0.15, 0.92);

  return {
    updated,
    predictedRetentionNow: Number(retention.toFixed(4)),
    shouldTriggerRemedial: consecutiveMisses >= 2,
    inOptimalZone: newMastery >= OPTIMAL_MIN && newMastery <= OPTIMAL_MAX,
    recommendedDifficulty: Number(recommendedDifficulty.toFixed(3)),
  };
}

/**
 * Predice la probabilidad de acierto de un ejercicio dada la maestría y su dificultad
 * para elegir la pregunta más cercana a la zona bayesiana óptima (75% - 80%).
 */
export function predictSuccessProbability(
  mastery: number,
  difficulty: number
): number {
  const delta = mastery - difficulty;
  return 1 / (1 + Math.exp(-4.2 * (delta + 0.25)));
}

/**
 * Selecciona la siguiente pregunta óptima en la zona 75% - 80% sin fatiga auditiva.
 */
export function selectOptimalQuestion<T extends { difficulty: number; conceptId: string }>(
  candidates: T[],
  masteryByConcept: Record<string, number>
): T | null {
  if (candidates.length === 0) return null;
  const targetSuccess = 0.775;
  let best = candidates[0];
  let bestDistance = Infinity;

  for (const candidate of candidates) {
    const mastery = masteryByConcept[candidate.conceptId] ?? 0.4;
    const predicted = predictSuccessProbability(mastery, candidate.difficulty);
    const dist = Math.abs(predicted - targetSuccess);
    if (dist < bestDistance) {
      bestDistance = dist;
      best = candidate;
    }
  }
  return best;
}

function clamp(v: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, v));
}
