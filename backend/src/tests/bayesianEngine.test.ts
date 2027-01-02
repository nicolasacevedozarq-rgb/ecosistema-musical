import test from 'node:test';
import assert from 'node:assert/strict';
import {
  computeExpandedHalfLifeDays,
  computeRetention,
  selectOptimalQuestion,
  updateBayesianProgress,
  ConceptProgressState,
} from '../services/bayesianEngine.js';
import { generateMidiBuffer, generateMusicXml } from '../services/musicExport.js';

function makeBaseState(): ConceptProgressState {
  const now = new Date('2027-01-01T12:00:00Z').toISOString();
  return {
    conceptId: 'C_T1_AUDIATION',
    masteryProbability: 0.45,
    storageStrength: 1.0,
    halfLifeDays: 7.0,
    totalTrials: 0,
    correctTrials: 0,
    consecutiveMisses: 0,
    lastPracticedAt: now,
    nextReviewAt: now,
    earSingingDone: false,
    chunkReadingDone: false,
    repertoireAnalysisDone: false,
    instrumentalPracticeDone: false,
    keysMastered: [],
    clientUpdatedAt: now,
  };
}

test('Storage-Scaled Decay expands half-life from 7 days to 30+ days and retains >80% at 90 days after 40 trials', () => {
  const initialHalfLife = computeExpandedHalfLifeDays(1.0, 0);
  assert.equal(initialHalfLife, 7.0);

  const consolidatedHalfLife = computeExpandedHalfLifeDays(1.5, 40);
  assert.ok(consolidatedHalfLife > 30, `Expected >30 days, got ${consolidatedHalfLife}`);

  const retentionAt90 = computeRetention(90, consolidatedHalfLife);
  assert.ok(retentionAt90 >= 0.82 && retentionAt90 <= 0.96, `Unexpected 90d retention: ${retentionAt90}`);
});

test('Bayesian engine updates mastery, unlocks competencies, and triggers remedial after 2 misses', () => {
  let state = makeBaseState();
  const r1 = updateBayesianProgress(state, true, 0.4, new Date('2027-01-01T12:05:00Z'), 'ear_singing', 'C');
  assert.ok(r1.updated.masteryProbability > state.masteryProbability);
  assert.equal(r1.updated.earSingingDone, true);
  assert.equal(r1.shouldTriggerRemedial, false);

  const r2 = updateBayesianProgress(r1.updated, false, 0.5, new Date('2027-01-01T12:10:00Z'));
  assert.equal(r2.shouldTriggerRemedial, false);

  const r3 = updateBayesianProgress(r2.updated, false, 0.5, new Date('2027-01-01T12:15:00Z'));
  assert.equal(r3.shouldTriggerRemedial, true);
});

test('selectOptimalQuestion picks candidate closest to 75%-80% success zone', () => {
  const chosen = selectOptimalQuestion(
    [
      { id: 'easy', conceptId: 'A', difficulty: 0.1 },
      { id: 'optimal', conceptId: 'A', difficulty: 0.55 },
      { id: 'hard', conceptId: 'A', difficulty: 0.95 },
    ],
    { A: 0.6 }
  );
  assert.equal(chosen?.id, 'optimal');
});

test('MusicXML and MIDI generators produce valid standard headers', () => {
  const events = [
    { midi: 60, startBeat: 0, durationBeats: 1 },
    { midi: 64, startBeat: 1, durationBeats: 1 },
    { midi: 67, startBeat: 2, durationBeats: 2 },
  ];
  const xml = generateMusicXml('Prueba II-V-I', 112, 0, events);
  assert.ok(xml.includes('<score-partwise version="4.0">'));
  assert.ok(xml.includes('<step>C</step>'));

  const midi = generateMidiBuffer(112, events);
  assert.equal(midi.subarray(0, 4).toString('ascii'), 'MThd');
  assert.ok(midi.includes(Buffer.from('MTrk')));
});
