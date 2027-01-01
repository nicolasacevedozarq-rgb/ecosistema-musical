import fs from 'node:fs';
import path from 'node:path';
import { Pool } from 'pg';
import {
  CONCEPTS_SEED,
  CONCEPT_EDGES_SEED,
  COURSES_SEED,
  QUESTIONS_SEED,
} from '../data/curriculumSeed.js';
import { ConceptProgressState } from '../services/bayesianEngine.js';

export interface UserProfile {
  userId: string;
  email: string;
  displayName: string;
  primaryInstrument: 'guitar' | 'piano' | 'voice' | 'integral';
  vocalRangeLow: string;
  vocalRangeHigh: string;
  preferredTuning: '12-TET' | '5-Limit-JI' | '7-Limit-JI';
  preferredContext: 'cadence_I_IV_V_I' | 'anchor_c' | 'drone_22db' | 'solo';
  onboardingCompleted: boolean;
  diagnosticEarScore: number;
  diagnosticMotorScore: number;
  diagnosticTheoryScore: number;
  clientUpdatedAt: string;
}

export interface PracticeSessionRecord {
  id: string;
  userId: string;
  sessionType: string;
  instrument: string;
  tuningSystem: string;
  startedAt: string;
  durationSeconds: number;
  accuracyRate: number;
  clientUpdatedAt: string;
}

export interface AchievementRecord {
  code: string;
  octalysisDrive: 'meaning' | 'accomplishment' | 'empowerment';
  titleEs: string;
  descriptionEs: string;
  unlockedAt: string;
}

interface LocalStoreSchema {
  profiles: Record<string, UserProfile>;
  progress: Record<string, Record<string, ConceptProgressState>>;
  sessions: Record<string, PracticeSessionRecord[]>;
  achievements: Record<string, AchievementRecord[]>;
}

const DATA_DIR = path.resolve(process.cwd(), 'data');
const STORE_PATH = path.join(DATA_DIR, 'offline_store.json');

export class EcosystemRepository {
  private pool: Pool | null = null;
  private localStore: LocalStoreSchema;
  public readonly mode: 'postgresql' | 'local-offline-json';

  constructor() {
    if (process.env.DATABASE_URL) {
      this.pool = new Pool({ connectionString: process.env.DATABASE_URL });
      this.mode = 'postgresql';
    } else {
      this.mode = 'local-offline-json';
    }
    this.localStore = this.loadLocalStore();
  }

  private loadLocalStore(): LocalStoreSchema {
    try {
      if (fs.existsSync(STORE_PATH)) {
        const raw = fs.readFileSync(STORE_PATH, 'utf-8');
        return JSON.parse(raw) as LocalStoreSchema;
      }
    } catch {
      // Fallback to fresh local store
    }
    return { profiles: {}, progress: {}, sessions: {}, achievements: {} };
  }

  private saveLocalStore(): void {
    try {
      if (!fs.existsSync(DATA_DIR)) {
        fs.mkdirSync(DATA_DIR, { recursive: true });
      }
      fs.writeFileSync(STORE_PATH, JSON.stringify(this.localStore, null, 2), 'utf-8');
    } catch {
      // Ignore read-only FS errors in restricted containers
    }
  }

  async getCurriculumGraph() {
    if (this.pool) {
      try {
        const [coursesRes, conceptsRes, edgesRes] = await Promise.all([
          this.pool.query('SELECT * FROM courses ORDER BY display_order ASC'),
          this.pool.query('SELECT * FROM concepts ORDER BY difficulty_tier ASC, id ASC'),
          this.pool.query('SELECT * FROM concept_edges'),
        ]);
        if (coursesRes.rows.length > 0) {
          return {
            courses: coursesRes.rows,
            concepts: conceptsRes.rows,
            edges: edgesRes.rows,
            questions: QUESTIONS_SEED,
          };
        }
      } catch {
        // Fallback seamlessly to canonical curriculum seed
      }
    }
    return {
      courses: COURSES_SEED,
      concepts: CONCEPTS_SEED,
      edges: CONCEPT_EDGES_SEED,
      questions: QUESTIONS_SEED,
    };
  }

  getOrCreateProfile(userId: string): UserProfile {
    if (!this.localStore.profiles[userId]) {
      const now = new Date().toISOString();
      this.localStore.profiles[userId] = {
        userId,
        email: `${userId}@ecosistema.local`,
        displayName: 'Músico Explorador',
        primaryInstrument: 'guitar',
        vocalRangeLow: 'C3',
        vocalRangeHigh: 'G3',
        preferredTuning: '12-TET',
        preferredContext: 'cadence_I_IV_V_I',
        onboardingCompleted: false,
        diagnosticEarScore: 0.5,
        diagnosticMotorScore: 0.5,
        diagnosticTheoryScore: 0.35,
        clientUpdatedAt: now,
      };
      this.saveLocalStore();
    }
    return this.localStore.profiles[userId];
  }

  upsertProfileWithTimestamp(incoming: Partial<UserProfile> & { userId: string }): UserProfile {
    const existing = this.getOrCreateProfile(incoming.userId);
    const incomingTs = incoming.clientUpdatedAt
      ? new Date(incoming.clientUpdatedAt).getTime()
      : Date.now();
    const existingTs = new Date(existing.clientUpdatedAt).getTime();

    if (incomingTs >= existingTs) {
      const merged: UserProfile = {
        ...existing,
        ...incoming,
        clientUpdatedAt: new Date(incomingTs).toISOString(),
      };
      this.localStore.profiles[incoming.userId] = merged;
      this.saveLocalStore();
      return merged;
    }
    return existing;
  }

  getUserProgressMap(userId: string): Record<string, ConceptProgressState> {
    if (!this.localStore.progress[userId]) {
      const now = new Date().toISOString();
      const map: Record<string, ConceptProgressState> = {};
      for (const c of CONCEPTS_SEED) {
        map[c.id] = {
          conceptId: c.id,
          masteryProbability: c.difficultyTier === 1 ? 0.42 : 0.25,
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
      this.localStore.progress[userId] = map;
      this.saveLocalStore();
    }
    return this.localStore.progress[userId];
  }

  /**
   * Resolución de conflictos offline-first por marca de tiempo (Last-Write-Wins por concepto).
   */
  mergeProgressRecords(
    userId: string,
    incomingRecords: ConceptProgressState[]
  ): { merged: Record<string, ConceptProgressState>; appliedCount: number; conflictsResolved: number } {
    const current = this.getUserProgressMap(userId);
    let appliedCount = 0;
    let conflictsResolved = 0;

    for (const rec of incomingRecords) {
      const existing = current[rec.conceptId];
      if (!existing) {
        current[rec.conceptId] = rec;
        appliedCount++;
        continue;
      }
      const inTs = new Date(rec.clientUpdatedAt || rec.lastPracticedAt).getTime();
      const exTs = new Date(existing.clientUpdatedAt || existing.lastPracticedAt).getTime();
      if (inTs >= exTs) {
        current[rec.conceptId] = rec;
        appliedCount++;
      } else {
        conflictsResolved++;
      }
    }

    this.localStore.progress[userId] = current;
    this.saveLocalStore();
    return { merged: current, appliedCount, conflictsResolved };
  }

  saveConceptProgress(userId: string, state: ConceptProgressState): void {
    const map = this.getUserProgressMap(userId);
    map[state.conceptId] = state;
    this.localStore.progress[userId] = map;
    this.saveLocalStore();
  }

  unlockAchievement(userId: string, achievement: AchievementRecord): AchievementRecord[] {
    const list = this.localStore.achievements[userId] ?? [];
    if (!list.some((a) => a.code === achievement.code)) {
      list.push(achievement);
      this.localStore.achievements[userId] = list;
      this.saveLocalStore();
    }
    return list;
  }

  getAchievements(userId: string): AchievementRecord[] {
    return this.localStore.achievements[userId] ?? [];
  }

  recordSession(session: PracticeSessionRecord): void {
    const list = this.localStore.sessions[session.userId] ?? [];
    list.unshift(session);
    this.localStore.sessions[session.userId] = list.slice(0, 100);
    this.saveLocalStore();
  }

  getSessions(userId: string): PracticeSessionRecord[] {
    return this.localStore.sessions[userId] ?? [];
  }
}
