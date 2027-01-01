-- ============================================================================
-- Ecosistema Exponencial de Teoría Musical y Armonía Moderna
-- PostgreSQL 15+ Relational Schema (13 Core Tables + concept_edges)
-- Supports Offline-First Sync with Timestamp Conflict Resolution
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Custom Enums
DO $$ BEGIN
  CREATE TYPE concept_edge_role AS ENUM (
    'prerequisite',
    'lateral',
    'instrument_bridge',
    'remedial'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE competency_type AS ENUM (
    'ear_singing',
    'chunk_reading',
    'repertoire_analysis',
    'instrumental_practice'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE tuning_system_type AS ENUM (
    '12-TET',
    '5-Limit-JI',
    '7-Limit-JI'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE subscription_tier AS ENUM (
    'free',
    'student',
    'pro',
    'conservatory'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- 1. users
CREATE TABLE IF NOT EXISTS users (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email             VARCHAR(255) UNIQUE NOT NULL,
  password_hash     TEXT,
  oauth_provider    VARCHAR(64),
  oauth_subject     VARCHAR(255),
  display_name      VARCHAR(120) NOT NULL,
  role              VARCHAR(32) NOT NULL DEFAULT 'learner',
  is_active         BOOLEAN NOT NULL DEFAULT TRUE,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. profiles
CREATE TABLE IF NOT EXISTS profiles (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id               UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  primary_instrument    VARCHAR(32) NOT NULL DEFAULT 'guitar', -- guitar, piano, voice, integral
  secondary_instruments JSONB NOT NULL DEFAULT '["piano"]'::jsonb,
  vocal_range_low       VARCHAR(8) NOT NULL DEFAULT 'C3',
  vocal_range_high      VARCHAR(8) NOT NULL DEFAULT 'G3',
  preferred_tuning      tuning_system_type NOT NULL DEFAULT '12-TET',
  preferred_context     VARCHAR(32) NOT NULL DEFAULT 'cadence_I_IV_V_I', -- cadence_I_IV_V_I, anchor_c, drone_22db, solo
  onboarding_completed  BOOLEAN NOT NULL DEFAULT FALSE,
  diagnostic_ear_score  DOUBLE PRECISION NOT NULL DEFAULT 0.5,
  diagnostic_motor_score DOUBLE PRECISION NOT NULL DEFAULT 0.5,
  diagnostic_theory_score DOUBLE PRECISION NOT NULL DEFAULT 0.35,
  daily_goal_minutes    INTEGER NOT NULL DEFAULT 15,
  target_success_min    DOUBLE PRECISION NOT NULL DEFAULT 0.75,
  target_success_max    DOUBLE PRECISION NOT NULL DEFAULT 0.80,
  client_updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. courses (8 Territories T0–T7)
CREATE TABLE IF NOT EXISTS courses (
  id              VARCHAR(32) PRIMARY KEY, -- T0 .. T7
  code            VARCHAR(16) NOT NULL UNIQUE,
  title           VARCHAR(160) NOT NULL,
  subtitle        VARCHAR(240) NOT NULL,
  description     TEXT NOT NULL,
  pedagogy_focus  JSONB NOT NULL DEFAULT '[]'::jsonb,
  display_order   INTEGER NOT NULL,
  color_hex       VARCHAR(16) NOT NULL DEFAULT '#0F766E',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. lessons
CREATE TABLE IF NOT EXISTS lessons (
  id                VARCHAR(64) PRIMARY KEY,
  course_id         VARCHAR(32) NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
  title             VARCHAR(180) NOT NULL,
  summary           TEXT NOT NULL,
  sound_before_sight_prompt TEXT NOT NULL,
  display_order     INTEGER NOT NULL,
  estimated_minutes INTEGER NOT NULL DEFAULT 10,
  phase_availability INTEGER NOT NULL DEFAULT 1, -- 1, 2, or 3
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. concepts (Knowledge Graph Nodes)
CREATE TABLE IF NOT EXISTS concepts (
  id                    VARCHAR(64) PRIMARY KEY,
  course_id             VARCHAR(32) NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
  lesson_id             VARCHAR(64) REFERENCES lessons(id) ON DELETE SET NULL,
  title                 VARCHAR(180) NOT NULL,
  concept_what          TEXT NOT NULL, -- "Qué es conceptualmente"
  concept_practice      TEXT NOT NULL, -- "Cómo se practica en la App"
  difficulty_tier       INTEGER NOT NULL DEFAULT 1 CHECK (difficulty_tier BETWEEN 1 AND 5),
  competencies_required JSONB NOT NULL DEFAULT '["ear_singing","chunk_reading","repertoire_analysis","instrumental_practice"]'::jsonb,
  keys_multiplier       BOOLEAN NOT NULL DEFAULT TRUE,
  graph_x               DOUBLE PRECISION NOT NULL DEFAULT 0.0,
  graph_y               DOUBLE PRECISION NOT NULL DEFAULT 0.0,
  metadata              JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Graph Edges: concept_edges (4 typed roles)
CREATE TABLE IF NOT EXISTS concept_edges (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_concept_id VARCHAR(64) NOT NULL REFERENCES concepts(id) ON DELETE CASCADE,
  target_concept_id VARCHAR(64) NOT NULL REFERENCES concepts(id) ON DELETE CASCADE,
  edge_role         concept_edge_role NOT NULL,
  weight            DOUBLE PRECISION NOT NULL DEFAULT 1.0,
  explanation_es    TEXT NOT NULL,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (source_concept_id, target_concept_id, edge_role)
);

CREATE INDEX IF NOT EXISTS idx_concept_edges_source ON concept_edges(source_concept_id);
CREATE INDEX IF NOT EXISTS idx_concept_edges_target ON concept_edges(target_concept_id);
CREATE INDEX IF NOT EXISTS idx_concept_edges_role ON concept_edges(edge_role);

-- 6. exercises
CREATE TABLE IF NOT EXISTS exercises (
  id                VARCHAR(64) PRIMARY KEY,
  concept_id        VARCHAR(64) NOT NULL REFERENCES concepts(id) ON DELETE CASCADE,
  lesson_id         VARCHAR(64) REFERENCES lessons(id) ON DELETE SET NULL,
  title             VARCHAR(180) NOT NULL,
  game_mode         VARCHAR(48) NOT NULL, -- ear_singing, chunk_reading, harmonic_surgery, chord_lab, combo_routine
  competency        competency_type NOT NULL,
  context_mode      VARCHAR(32) NOT NULL DEFAULT 'cadence_I_IV_V_I',
  difficulty        DOUBLE PRECISION NOT NULL DEFAULT 0.5 CHECK (difficulty BETWEEN 0.05 AND 0.99),
  payload           JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. questions
CREATE TABLE IF NOT EXISTS questions (
  id                VARCHAR(64) PRIMARY KEY,
  exercise_id       VARCHAR(64) NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
  prompt_es         TEXT NOT NULL,
  tonal_key         VARCHAR(16) NOT NULL DEFAULT 'C',
  musical_stimulus  JSONB NOT NULL DEFAULT '{}'::jsonb, -- MIDI notes, chord symbols, rhythm pattern, MusicXML ref
  question_type     VARCHAR(32) NOT NULL DEFAULT 'multiple_choice', -- multiple_choice, ear_match, fretboard_tap, keyboard_play, vocal_pitch, harmonic_arrow
  difficulty        DOUBLE PRECISION NOT NULL DEFAULT 0.5,
  graph_hint_es     TEXT NOT NULL,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. answers
CREATE TABLE IF NOT EXISTS answers (
  id                VARCHAR(64) PRIMARY KEY,
  question_id       VARCHAR(64) NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
  label_es          TEXT NOT NULL,
  value_code        VARCHAR(64) NOT NULL,
  is_correct        BOOLEAN NOT NULL DEFAULT FALSE,
  explanation_es    TEXT NOT NULL,
  remedial_concept_id VARCHAR(64) REFERENCES concepts(id) ON DELETE SET NULL
);

-- 9. practice_sessions
CREATE TABLE IF NOT EXISTS practice_sessions (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  session_type      VARCHAR(48) NOT NULL DEFAULT 'adaptive_daily', -- adaptive_daily, vocal_10min, guitar_10min, combo_virtual, diagnostic
  instrument        VARCHAR(32) NOT NULL DEFAULT 'guitar',
  tuning_system     tuning_system_type NOT NULL DEFAULT '12-TET',
  started_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ended_at          TIMESTAMPTZ,
  duration_seconds  INTEGER NOT NULL DEFAULT 0,
  accuracy_rate     DOUBLE PRECISION,
  notes_summary     TEXT,
  client_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. attempts
CREATE TABLE IF NOT EXISTS attempts (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  session_id          UUID REFERENCES practice_sessions(id) ON DELETE SET NULL,
  concept_id          VARCHAR(64) NOT NULL REFERENCES concepts(id) ON DELETE CASCADE,
  exercise_id         VARCHAR(64) REFERENCES exercises(id) ON DELETE SET NULL,
  question_id         VARCHAR(64) REFERENCES questions(id) ON DELETE SET NULL,
  selected_answer_id  VARCHAR(64) REFERENCES answers(id) ON DELETE SET NULL,
  is_correct          BOOLEAN NOT NULL,
  response_time_ms    INTEGER NOT NULL DEFAULT 0,
  cents_deviation     DOUBLE PRECISION, -- Phase 2 vocal pitch tracking
  vocal_diagnosis     VARCHAR(32),      -- flat, sharp, scooping, drift, octave_ok
  tonal_key           VARCHAR(16) NOT NULL DEFAULT 'C',
  competency          competency_type NOT NULL DEFAULT 'ear_singing',
  bayesian_before     DOUBLE PRECISION NOT NULL DEFAULT 0.35,
  bayesian_after      DOUBLE PRECISION NOT NULL DEFAULT 0.50,
  client_updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_attempts_user_concept ON attempts(user_id, concept_id);
CREATE INDEX IF NOT EXISTS idx_attempts_created ON attempts(created_at DESC);

-- 11. progress (Bayesian Mastery + Storage-Scaled Decay state per user & concept)
CREATE TABLE IF NOT EXISTS progress (
  id                        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id                   UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  concept_id                VARCHAR(64) NOT NULL REFERENCES concepts(id) ON DELETE CASCADE,
  mastery_probability       DOUBLE PRECISION NOT NULL DEFAULT 0.35 CHECK (mastery_probability BETWEEN 0.01 AND 0.99),
  storage_strength          DOUBLE PRECISION NOT NULL DEFAULT 1.0,  -- Scales half-life from 7 to 30+ days
  half_life_days            DOUBLE PRECISION NOT NULL DEFAULT 7.0,
  total_trials              INTEGER NOT NULL DEFAULT 0,
  correct_trials            INTEGER NOT NULL DEFAULT 0,
  consecutive_misses        INTEGER NOT NULL DEFAULT 0,
  ear_singing_done          BOOLEAN NOT NULL DEFAULT FALSE,
  chunk_reading_done        BOOLEAN NOT NULL DEFAULT FALSE,
  repertoire_analysis_done  BOOLEAN NOT NULL DEFAULT FALSE,
  instrumental_practice_done BOOLEAN NOT NULL DEFAULT FALSE,
  keys_mastered             JSONB NOT NULL DEFAULT '[]'::jsonb,
  last_practiced_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  next_review_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  client_updated_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at                TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, concept_id)
);

CREATE INDEX IF NOT EXISTS idx_progress_user_review ON progress(user_id, next_review_at);

-- 12. achievements (Octalysis White Hat: Meaning, Mastery, Creativity)
CREATE TABLE IF NOT EXISTS achievements (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  code              VARCHAR(64) NOT NULL,
  octalysis_drive   VARCHAR(32) NOT NULL, -- meaning, accomplishment, empowerment
  title_es          VARCHAR(160) NOT NULL,
  description_es    TEXT NOT NULL,
  unlocked_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  client_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, code)
);

-- 13. subscriptions
CREATE TABLE IF NOT EXISTS subscriptions (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  tier              subscription_tier NOT NULL DEFAULT 'free',
  status            VARCHAR(32) NOT NULL DEFAULT 'active', -- active, trialing, past_due, canceled
  platform          VARCHAR(32) NOT NULL DEFAULT 'android_tablet', -- android_tablet, windows, web
  current_period_start TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  current_period_end   TIMESTAMPTZ,
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
