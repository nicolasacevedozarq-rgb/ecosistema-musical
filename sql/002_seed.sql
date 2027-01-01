-- ============================================================================
-- Seed Data: 8 Territories (T0–T7), Knowledge Graph Nodes, Typed Edges,
-- Exercises, Questions & Explanatory Answers (Sound before Sight)
-- ============================================================================

INSERT INTO courses (id, code, title, subtitle, description, pedagogy_focus, display_order, color_hex) VALUES
  ('T0', 'T0', 'Acústica, Serie Armónica y Ergonomía', 'Física del sonido, parciales y alineación corporal',
   'Diferencia entre sonido musical y ruido; vibración, período, frecuencia (Hz, La=440), altura, timbre e intensidad. Serie armónica (concomitantes) como base de tensión melodía–acorde. Postura, alineación y apoyo.',
   '["Willems","Dalcroze"]'::jsonb, 0, '#0F766E'),
  ('T1', 'T1', 'Oído Interno, Audiación y Do Móvil', 'Sound before Sight en contexto tonal y métrico',
   'Escuchar y comprender en contexto tonal (modo y nota de reposo) antes de leer. Solfeo relativo (Do móvil con sílabas cromáticas), fononimia y transcripción auditiva progresiva.',
   '["Edwin Gordon (MLT)","Kodály","Willems"]'::jsonb, 1, '#0284C7'),
  ('T2', 'T2', 'Lectura Multiclave y Transporte', '7 claves por Do central, chunking y look ahead',
   'Las 7 claves conectadas por el Do central (prioridad Sol y Fa en 4.ª). Percepción por bloques (chunking), anticipación visual (look ahead), tablatura híbrida y 3 vías de transporte.',
   '["Kodály","Suzuki"]'::jsonb, 2, '#4F46E5'),
  ('T3', 'T3', 'Ritmo, Métrica y Polirritmia', 'Macropulso, compases compuestos y ritmo armónico',
   'Macropulso/micropulso; compases simples vs. compuestos (numerador x3, denominador x2, unidad con puntillo); síncopa, anticipación, ritmo armónico, hemiola, modulación métrica, fase y Fibonacci.',
   '["Edwin Gordon (MLT)","Dalcroze","Orff"]'::jsonb, 3, '#7C3AED'),
  ('T4', 'T4', 'Escalas, Armaduras, Intervalos y Modos', '12 escalas, 3 enarmonías, inversión 9-n y 7 modos',
   '12 escalas mayores prácticas (3 enarmonías: Si/Dob, Fa#/Solb, Do#/Reb); 3 menores (natural, armónica con 1T½, melódica). Intervalos por armadura e inversión (9-n) y por función. 7 modos griegos, alterados y simétricos.',
   '["Edwin Gordon (MLT)","Kodály","Orff"]'::jsonb, 4, '#DB2777'),
  ('T5', 'T5', 'Acordes, Voces y Contrapunto', 'Tríadas, cuatríadas, continuidad armónica y cuartal',
   'Tríadas y 7 cuatríadas diatónicas; inversiones y disposición cerrada vs. abierta; continuidad armónica (mantener notas comunes) y paralelismo. Contrapunto, armonía cuartal/quintal, híbridos (V7sus4) y policordios.',
   '["Orff","Suzuki"]'::jsonb, 5, '#D97706'),
  ('T6', 'T6', 'Armonía Funcional y Rearmonización', 'T/S/D, cadencias, dominantes secundarios y cirugía',
   'Tónica, subdominante, dominante (mayor y menor); cadencias (auténtica, plagal, compuesta, rota); dominantes secundarios y por extensión; IIm7 relativos e intercalados; cadenas mixtas; intercambio modal (SDM); pedal y modulación.',
   '["Edwin Gordon (MLT)","Berklee"]'::jsonb, 6, '#059669'),
  ('T7', 'T7', 'Escala–Acorde, Arreglos, Historia y DAW', 'Tensiones disponibles, semáforo modal y MIDI/MusicXML',
   'Tensiones disponibles (9, 11, 13 y alteradas) y escalas exactas (Mixolidia, Lidia b7, Locria #2, Frigia, Alterada). Arreglos para combo/big band, orquestación, reducción al piano, historia/estética y DAW/MIDI.',
   '["Berklee","Orff"]'::jsonb, 7, '#0D9488')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lessons (id, course_id, title, summary, sound_before_sight_prompt, display_order, estimated_minutes, phase_availability) VALUES
  ('L0_1', 'T0', 'Serie Armónica y Frecuencia (La=440)', 'Aísla los parciales 1 a 16 sobre una fundamental y escucha cómo nace la tríada mayor y la séptima natural.', 'Escucha la fundamental Do2 (65.4 Hz) y activa los parciales 2, 3, 4 y 5 antes de mirar sus proporciones.', 1, 10, 1),
  ('L1_1', 'T1', 'Audiación en Contexto Tonal y Do Móvil', 'Interioriza tónica y dominante con cadencia I-IV-V-I y drone a -22 dB usando sílabas de Do móvil.', 'Escucha la cadencia preparatoria I-IV-V-I, canta la nota de reposo (Do) y responde antes de ver la partitura.', 1, 10, 1),
  ('L2_1', 'T2', 'Puente Do Central, Chunking y Tab Híbrida', 'Conecta clave de Sol, clave de Fa y tablatura híbrida de guitarra entrenando look ahead.', 'Reconoce el contorno del bloque de 3 notas de oído y luego identifica su posición en el Gran Pentagrama y mástil.', 1, 12, 1),
  ('L3_1', 'T3', 'Contraste Binario vs. Ternario y Ritmo Armónico', 'Siente el macropulso binario (2/4, 4/4) frente al compuesto ternario (6/8, 12/8) y ubica los IIm7 en partes fuertes.', 'Balancea el peso corporal (Dalcroze) entre división en 2 y división en 3 antes de leer figuras.', 1, 10, 1),
  ('L4_1', 'T4', '12 Escalas, Reparador de Alteraciones e Intervalos 9-n', 'Domina las 12 escalas mayores, las 3 enarmonías prácticas y el cálculo relámpago de intervalos por función e inversión.', 'Canta el color del modo sobre nota pedal y repara la escala alterando siempre la nota derecha.', 1, 15, 1),
  ('L5_1', 'T5', 'Cuatríadas Diatónicas y Continuidad Armónica', 'Construye Maj7, m7, 7 y m7b5 enlazando voces por notas comunes en Piano Complementario y formas CAGED.', 'Escucha la transformación de Maj7 -> 7 -> m7 -> m7b5 sintiendo el descenso cromático de 7ª y 3ª.', 1, 15, 1),
  ('L6_1', 'T6', 'Cirugía Armónica en 4 Pasos y Sustituto Tritonal', 'Analiza lead sheets con grados romanos, flechas enteras de 5ª justa y flechas punteadas de sustituto tritonal.', 'Escucha la resolución del tritono (3ª y 7ª compartidas) entre V7 y subV7 antes de trazar la flecha punteada.', 1, 15, 1),
  ('L7_1', 'T7', 'Semáforo Escala–Acorde y Exportación DAW/MIDI', 'Asigna tensiones disponibles (9, 11, 13) evitando notas a evitar y exporta arreglos en MusicXML y MIDI.', 'Prueba cada tensión sobre el voicing de combo para clasificarla en verde (disponible), ámbar (paso) o rojo (evitar).', 1, 15, 3)
ON CONFLICT (id) DO NOTHING;

INSERT INTO concepts (id, course_id, lesson_id, title, concept_what, concept_practice, difficulty_tier, graph_x, graph_y, metadata) VALUES
  ('C_T0_HARMONICS', 'T0', 'L0_1', 'Serie Armónica y Concomitantes',
   'Los armónicos naturales sobre una fundamental (1:1, 2:1, 3:2, 5:4, 7:4) explican la resonancia de la tríada mayor, la Entonación Justa y la tensión melodía–acorde.',
   'Aísla parciales 1–16 en el simulador de espectro y compara 12-TET frente a Entonación Justa 5-Limit y 7-Limit.',
   1, 0.08, 0.25, '{"tuningDemo": true, "partials": 16}'::jsonb),
  ('C_T0_ERGONOMICS', 'T0', 'L0_1', 'Ergonomía, Postura y Apoyo',
   'Alineación de columna, hombros sueltos, muñeca neutra en guitarra/piano y apoyo diafragmático elástico en canto.',
   'Checklist anatómico previo a cada sesión de 10 minutos para evitar tensión laríngea o sobrecarga tendinosa.',
   1, 0.08, 0.65, '{"checklist": ["Columna alineada","Mandíbula relajada","Muñeca neutra","Apoyo elástico"]}'::jsonb),

  ('C_T1_AUDIATION', 'T1', 'L1_1', 'Audiación y Centro Tonal (Do Móvil)',
   'Oír internamente la nota de reposo (tónica) y las tendencias de cada grado en contexto modal antes de nombrar símbolos.',
   'Cadencia preparatoria I–IV–V–I o Drone a -22 dB; cantar grados con sílabas Do Móvil y reconocer funciones al oído.',
   1, 0.22, 0.30, '{"solfege": ["Do","Re","Mi","Fa","Sol","La","Ti"]}'::jsonb),
  ('C_T1_VOCAL_DRILLS', 'T1', 'L1_1', '5 Drills Vocales sobre Drone',
   'Coordinación oído–voz medida en cents (±50c acierto, ±25c precisión) separando percepción auditiva de control motor.',
   'Rutina diaria de 10 min: Hum and hold, Slide to the target, Wrong on purpose, Silent first y Echo patterns.',
   2, 0.22, 0.72, '{"drills": ["Hum and hold","Slide to the target","Wrong on purpose","Silent first","Echo patterns"]}'::jsonb),

  ('C_T2_MULTICLEF', 'T2', 'L2_1', 'Do Central, Lectura por Bloques y Look Ahead',
   'Conexión de las 7 claves en torno al Do central (C4), lectura por contornos (chunking) y anticipación ocular.',
   'Oculta el compás activo en el Gran Pentagrama y enlaza bloques de 3 notas con teclado y tablatura híbrida.',
   2, 0.36, 0.28, '{"clefs": ["Sol","Fa 4ª","Do 3ª","Do 4ª","Do 1ª","Do 2ª","Fa 3ª"]}'::jsonb),
  ('C_T2_CAGED_BRIDGE', 'T2', 'L2_1', 'Mástil CAGED, Landmarks y Tab Híbrida',
   'Secuencia en 7 pasos: cuerdas al aire, 6ª/5ª, trastes 3-5-7-9-12, octavas, zonas 0-5/5-9/9-12, 5 formas CAGED y puente a clave de Sol.',
   'Ubica notas guía y formas CAGED sobre el diapasón interactivo sincronizado con el pentagrama y piano.',
   2, 0.36, 0.70, '{"zones": ["0-5","5-9","9-12"], "shapes": ["C","A","G","E","D"]}'::jsonb),

  ('C_T3_RHYTHM_METER', 'T3', 'L3_1', 'Contraste Binario/Ternario y Compases Compuestos',
   'Macropulso vs. micropulso; paso de simple a compuesto (numerador ×3, denominador ×2, unidad con puntillo) y síncopa.',
   'Contraste auditivo binario/ternario con metrónomo Tap Tempo y ubicación de acordes IIm7 en partes fuertes.',
   2, 0.50, 0.22, '{"simpleToCompound": {"2/4":"6/8","3/4":"9/8","4/4":"12/8"}}'::jsonb),

  ('C_T4_SCALES_KEYS', 'T4', 'L4_1', '12 Escalas, 3 Enarmonías y Reparador',
   'Círculo de Quintas con 12 tonalidades prácticas (Si/Dob, Fa#/Solb, Do#/Reb) y 3 escalas menores (natural, armónica 1T½, melódica).',
   'Reparador de escalas (alterar siempre la nota derecha) y rotación automática por el Círculo de Quintas.',
   2, 0.52, 0.62, '{"enharmonics": [["B","Cb"],["F#","Gb"],["C#","Db"]]}'::jsonb),
  ('C_T4_INTERVALS_MODES', 'T4', 'L4_1', 'Intervalos (9 - n) y 7 Modos Griegos',
   'Cálculo de intervalos por armadura, inversión (9 - n) y rol funcional (2ª escala, 3ª modo, 4ª/5ª función, 6ª menor) más color modal.',
   'Cálculo relámpago de inversiones e improvisación modal sobre nota pedal comparando Jónico, Dórico, Frigio, Lidio, Mixolidio, Eólico y Locrio.',
   3, 0.64, 0.35, '{"formula": "9 - n", "modes": ["Jónico","Dórico","Frigio","Lidio","Mixolidio","Eólico","Locrio"]}'::jsonb),

  ('C_T5_CHORDS_VOICINGS', 'T5', 'L5_1', 'Cuatríadas Diatónicas y Continuidad Armónica',
   'Construcción de Maj7, m7, 7 y m7b5, inversiones cerradas/abiertas, mantenimiento de notas comunes y Piano Complementario.',
   'Transformador dinámico de acordes y enlaces II–V–I manteniendo notas comunes entre el teclado y formas CAGED.',
   3, 0.72, 0.72, '{"qualities": ["Maj7","m7","7","m7b5"]}'::jsonb),

  ('C_T6_FUNCTIONAL_SURGERY', 'T6', 'L6_1', 'Cirugía Armónica en 4 Pasos y Sustituto Tritonal',
   'Análisis funcional T/S/D, dominantes secundarios/extensión, IIm7 relativos, intercambio modal (SDM), flechas enteras (5ªJ) y punteadas (subV7).',
   'Cirugía en 4 pasos sobre lead sheets de jazz, blues y pop trazando grados romanos y flechas de resolución.',
   4, 0.84, 0.35, '{"steps": ["Tonalidad y grados","Flechas de dominante","IIm7 relativos","Cadencias e intercambio modal"]}'::jsonb),

  ('C_T7_CHORD_SCALE_DAW', 'T7', 'L7_1', 'Semáforo Escala–Acorde y Exportación MIDI/MusicXML',
   'Selección de tensiones disponibles (9, 11, 13, b9, #9, #11, b13), escalas exactas (Mixolidia, Lidia b7, Locria #2, Alterada) y flujo DAW.',
   'Semáforo escala–acorde sobre progresiones en el Piano Roll y exportación directa a archivo MIDI (.mid) y MusicXML.',
   5, 0.93, 0.62, '{"scales": ["Mixolidia","Lidia b7","Locria #2","Frigia","Alterada"]}'::jsonb)
ON CONFLICT (id) DO NOTHING;

-- Typed Knowledge Graph Edges (prerequisite, lateral, instrument_bridge, remedial)
INSERT INTO concept_edges (source_concept_id, target_concept_id, edge_role, weight, explanation_es) VALUES
  ('C_T0_HARMONICS', 'C_T1_AUDIATION', 'prerequisite', 1.0, 'La serie armónica fundamenta la estabilidad de la tónica y la quinta justa en la audiación.'),
  ('C_T0_ERGONOMICS', 'C_T1_VOCAL_DRILLS', 'prerequisite', 0.9, 'Sin postura y apoyo elástico aparecen desvíos de afinación (flat o sharp) en el canto.'),
  ('C_T1_AUDIATION', 'C_T2_MULTICLEF', 'prerequisite', 1.0, 'Principio Sound before Sight: audiar el patrón antes de leerlo en el Gran Pentagrama.'),
  ('C_T1_AUDIATION', 'C_T4_SCALES_KEYS', 'prerequisite', 1.0, 'El oído tonal en Do Móvil da sentido auditivo a las 12 armaduras del Círculo de Quintas.'),
  ('C_T1_AUDIATION', 'C_T1_VOCAL_DRILLS', 'lateral', 0.85, 'Cantar sobre drone a -22 dB consolida la audiación interna con coordinación vocal.'),
  ('C_T2_CAGED_BRIDGE', 'C_T5_CHORDS_VOICINGS', 'instrument_bridge', 0.95, 'Puente instrumental: cada forma móvil CAGED en guitarra se traduce a enlaces en Piano Complementario.'),
  ('C_T2_MULTICLEF', 'C_T2_CAGED_BRIDGE', 'instrument_bridge', 0.9, 'La tablatura híbrida conecta el mástil (zonas 0-5/5-9/9-12) con la clave de Sol.'),
  ('C_T3_RHYTHM_METER', 'C_T6_FUNCTIONAL_SURGERY', 'lateral', 0.8, 'El ritmo armónico dicta que el IIm7 relativo suele caer en parte fuerte antes del V7.'),
  ('C_T4_SCALES_KEYS', 'C_T4_INTERVALS_MODES', 'prerequisite', 1.0, 'Las armaduras permiten calcular intervalos y su inversión (9 - n) sin contar semitonos uno a uno.'),
  ('C_T4_INTERVALS_MODES', 'C_T5_CHORDS_VOICINGS', 'prerequisite', 1.0, 'La 3ª define el modo y la 7ª completa la cuatríada funcional.'),
  ('C_T5_CHORDS_VOICINGS', 'C_T6_FUNCTIONAL_SURGERY', 'prerequisite', 1.0, 'Reconocer las notas guía (3ª y 7ª) permite identificar dominantes secundarios y sustitutos tritonales.'),
  ('C_T6_FUNCTIONAL_SURGERY', 'C_T7_CHORD_SCALE_DAW', 'prerequisite', 1.0, 'La función armónica del acorde determina qué escala y tensiones disponibles están en verde.'),
  -- Remedial routes triggered automatically on repeated misses
  ('C_T6_FUNCTIONAL_SURGERY', 'C_T5_CHORDS_VOICINGS', 'remedial', 1.0, 'Si fallas en identificar sustitutos tritonales, repasa el tritono interno (3ª y 7ª) en cuatríadas dominantes.'),
  ('C_T5_CHORDS_VOICINGS', 'C_T4_INTERVALS_MODES', 'remedial', 1.0, 'Si confundes Maj7 y 7 o inversiones, refuerza el cálculo relámpago de intervalos por 9 - n.'),
  ('C_T4_INTERVALS_MODES', 'C_T1_AUDIATION', 'remedial', 1.0, 'Si el color modal cuesta identificarlo, vuelve a cantar los grados sobre nota pedal (drone).'),
  ('C_T7_CHORD_SCALE_DAW', 'C_T6_FUNCTIONAL_SURGERY', 'remedial', 1.0, 'Para elegir la escala exacta (Lidia b7 vs. Alterada), confirma primero si el dominante resuelve a tónica o es sustituto tritonal.')
ON CONFLICT (source_concept_id, target_concept_id, edge_role) DO NOTHING;

-- Exercises & Questions for Phase 1 MVP Adaptive Engine
INSERT INTO exercises (id, concept_id, lesson_id, title, game_mode, competency, context_mode, difficulty, payload) VALUES
  ('EX_T0_HARM_1', 'C_T0_HARMONICS', 'L0_1', 'Identificación en la Serie Armónica', 'ear_singing', 'ear_singing', 'drone_22db', 0.35, '{"fundamentalMidi": 48}'::jsonb),
  ('EX_T1_AUD_1', 'C_T1_AUDIATION', 'L1_1', 'Tendencia de Grados en Do Móvil', 'ear_singing', 'ear_singing', 'cadence_I_IV_V_I', 0.40, '{"cadence": [60,65,67,60]}'::jsonb),
  ('EX_T2_CAGED_1', 'C_T2_CAGED_BRIDGE', 'L2_1', 'Regla del Traste 5 y Formas de Octava', 'chunk_reading', 'instrumental_practice', 'anchor_c', 0.45, '{"fretZone": "0-5"}'::jsonb),
  ('EX_T3_METER_1', 'C_T3_RHYTHM_METER', 'L3_1', 'Conversión Simple a Compuesto', 'chunk_reading', 'chunk_reading', 'solo', 0.45, '{"bpm": 92}'::jsonb),
  ('EX_T4_INV_1', 'C_T4_INTERVALS_MODES', 'L4_1', 'Inversión Relámpago (9 - n) y Modos', 'chord_lab', 'repertoire_analysis', 'drone_22db', 0.55, '{"formula": "9-n"}'::jsonb),
  ('EX_T5_VOIC_1', 'C_T5_CHORDS_VOICINGS', 'L5_1', 'Notas Guía y Continuidad en II-V-I', 'chord_lab', 'instrumental_practice', 'cadence_I_IV_V_I', 0.62, '{"progression": ["Dm7","G7","Cmaj7"]}'::jsonb),
  ('EX_T6_SURG_1', 'C_T6_FUNCTIONAL_SURGERY', 'L6_1', 'Cirugía Armónica: Flecha Entera vs. Punteada', 'harmonic_surgery', 'repertoire_analysis', 'cadence_I_IV_V_I', 0.72, '{"standard": "Autumn Leaves / Blues"}'::jsonb),
  ('EX_T7_SCALE_1', 'C_T7_CHORD_SCALE_DAW', 'L7_1', 'Semáforo Escala-Acorde sobre subV7', 'combo_routine', 'repertoire_analysis', 'drone_22db', 0.80, '{"chord": "Db7"}'::jsonb)
ON CONFLICT (id) DO NOTHING;

INSERT INTO questions (id, exercise_id, prompt_es, tonal_key, musical_stimulus, question_type, difficulty, graph_hint_es) VALUES
  ('Q_T0_1', 'EX_T0_HARM_1', 'Al aislar el 5.º parcial (proporción 5:4) sobre una fundamental Do, ¿qué intervalo en Entonación Justa aparece?', 'C', '{"midiNotes":[48,60,67,72,76],"playAs":"arpeggio"}'::jsonb, 'multiple_choice', 0.35, 'Recuerda la serie armónica: 1=Fund, 2=8ª, 3=5ªJ, 4=8ª, 5=3ªM pura (-13.7 cents vs 12-TET).'),
  ('Q_T1_1', 'EX_T1_AUD_1', 'Tras escuchar la cadencia preparatoria I–IV–V–I en Do Mayor, suena el grado sensible que pide resolver medio tono hacia arriba. ¿Qué sílaba de Do Móvil es?', 'C', '{"cadence":[[60,64,67],[60,65,69],[59,62,67],[60,64,67]],"targetMidi":71}'::jsonb, 'ear_match', 0.40, 'En Do Móvil, el 7.º grado mayor tiene fuerte atracción ascendente hacia Do (tónica).'),
  ('Q_T2_1', 'EX_T2_CAGED_1', 'En guitarra estándar (E-A-D-G-B-E), ¿en qué par de cuerdas cambia la "Regla del Traste 5" al traste 4 para igualar la nota al aire?', 'C', '{"midiNotes":[55,59]}'::jsonb, 'multiple_choice', 0.45, 'Entre la 3.ª cuerda (Sol) y la 2.ª cuerda (Si) hay una 3.ª Mayor (4 semitonos), no una 4.ª Justa.'),
  ('Q_T3_1', 'EX_T3_METER_1', 'Aplicando la regla de conversión (numerador ×3, denominador ×2), ¿cuál es el compás compuesto equivalente a un 2/4 simple binario?', 'C', '{"beats":6,"subdivision":3}'::jsonb, 'multiple_choice', 0.45, '2 × 3 = 6 pulsos de corchea agrupados en 2 macropulsos de negra con puntillo.'),
  ('Q_T4_1', 'EX_T4_INV_1', 'Usando la regla de inversión (9 - n) y el intercambio de cualidad (Mayor ↔ menor), ¿en qué se invierte una 3.ª Mayor?', 'C', '{"midiNotes":[60,64,72]}'::jsonb, 'multiple_choice', 0.55, '9 - 3 = 6, y una cualidad Mayor al invertirse se transforma en menor.'),
  ('Q_T5_1', 'EX_T5_VOIC_1', 'En un enlace II–V–I en Do Mayor (Dm7 → G7 → Cmaj7), ¿qué movimiento minimalista realiza la 7.ª de Dm7 (Do) al pasar a G7?', 'C', '{"chords":[[62,65,69,72],[62,65,67,71],[60,64,67,71]]}'::jsonb, 'multiple_choice', 0.62, 'Continuidad armónica: la 7.ª del IIm7 desciende un semitono (Do → Si) para convertirse en la 3.ª del V7.'),
  ('Q_T6_1', 'EX_T6_SURG_1', 'En la Cirugía Armónica de Dm7 → Db7 → Cmaj7, ¿qué tipo de flecha conecta Db7 con Cmaj7 y por qué funciona?', 'C', '{"chords":[[62,65,69,72],[61,65,68,71],[60,64,67,71]]}'::jsonb, 'harmonic_arrow', 0.72, 'Db7 es el sustituto tritonal de G7: ambos comparten el mismo tritono (Fa y Si/Dob) con roles invertidos.'),
  ('Q_T7_1', 'EX_T7_SCALE_1', 'Sobre un acorde dominante sustituto tritonal (subV7 como Db7 resolviendo a Cmaj7), ¿qué escala en verde del Semáforo Escala–Acorde preserva la #11 diatónica?', 'C', '{"midiNotes":[61,63,65,67,68,70,71]}'::jsonb, 'multiple_choice', 0.80, 'La escala Lidia b7 (4.º modo de la menor melódica) aporta 9, #11 y 13 sin notas a evitar.')
ON CONFLICT (id) DO NOTHING;

INSERT INTO answers (id, question_id, label_es, value_code, is_correct, explanation_es, remedial_concept_id) VALUES
  ('A_T0_1A', 'Q_T0_1', 'Tercera Mayor justa (Mi, -13.7 cents vs 12-TET)', 'M3_JI', TRUE, 'Exacto. El 5.º parcial tiene proporción 5:4, originando la 3.ª Mayor resonante sin batimientos.', NULL),
  ('A_T0_1B', 'Q_T0_1', 'Quinta Justa (Sol, proporción 3:2)', 'P5_JI', FALSE, 'La 5.ª Justa es el 3.er parcial (3:2). El 5.º parcial (5:4) corresponde a la 3.ª Mayor (Mi). Revisa el simulador de parciales.', 'C_T0_HARMONICS'),
  ('A_T0_1C', 'Q_T0_1', 'Séptima menor armónica (Sib, proporción 7:4)', 'm7_JI', FALSE, 'La proporción 7:4 corresponde al 7.º parcial (base de la afinación 7-Limit JI). El 5.º parcial es 5:4 (3.ª Mayor).', 'C_T0_HARMONICS'),

  ('A_T1_1A', 'Q_T1_1', 'Ti (7.º grado sensible)', 'TI', TRUE, 'Correcto. En Do Móvil, Ti crea la máxima tensión tonal ascendente hacia Do (tónica).', NULL),
  ('A_T1_1B', 'Q_T1_1', 'Fa (4.º grado subdominante)', 'FA', FALSE, 'Fa tiende a resolver descendiendo medio tono hacia Mi (3.ª del acorde de tónica), no ascendiendo hacia Do.', 'C_T1_AUDIATION'),
  ('A_T1_1C', 'Q_T1_1', 'Sol (5.º grado dominante)', 'SOL', FALSE, 'Sol es la dominante estable (parcial 3); la sensible que pide resolver por semitono ascendente es Ti.', 'C_T1_AUDIATION'),

  ('A_T2_1A', 'Q_T2_1', 'Entre 3.ª cuerda (Sol) y 2.ª cuerda (Si)', 'G_TO_B', TRUE, 'Exacto. La afinación estándar rompe el patrón de 4.ª justa entre 3.ª y 2.ª cuerda (3.ª Mayor = traste 4), clave para todas las formas de octava y CAGED.', NULL),
  ('A_T2_1B', 'Q_T2_1', 'Entre 2.ª cuerda (Si) y 1.ª cuerda (Mi)', 'B_TO_E', FALSE, 'De Si a Mi hay una 4.ª Justa (traste 5). El ajuste al traste 4 ocurre entre 3.ª (Sol) y 2.ª (Si).', 'C_T2_CAGED_BRIDGE'),
  ('A_T2_1C', 'Q_T2_1', 'Entre 5.ª cuerda (La) y 4.ª cuerda (Re)', 'A_TO_D', FALSE, 'Las cuerdas graves (6ª-5ª-4ª-3ª) están todas afinadas por 4.ª Justa (traste 5).', 'C_T2_CAGED_BRIDGE'),

  ('A_T3_1A', 'Q_T3_1', '6/8 (dos pulsos de negra con puntillo)', '6_8', TRUE, 'Correcto: 2×3 = 6 y 4×2 = 8. Mantiene 2 macropulsos binarios pero con micropulso ternario.', NULL),
  ('A_T3_1B', 'Q_T3_1', '3/4 (tres pulsos de negra)', '3_4', FALSE, '3/4 es un compás simple ternario (3 macropulsos con división binaria), no un compuesto de 2 macropulsos.', 'C_T3_RHYTHM_METER'),
  ('A_T3_1C', 'Q_T3_1', '9/8 (tres pulsos de negra con puntillo)', '9_8', FALSE, '9/8 es el compuesto equivalente al 3/4 (3×3=9, 4×2=8). Para 2/4 corresponde 6/8.', 'C_T3_RHYTHM_METER'),

  ('A_T4_1A', 'Q_T4_1', 'Sexta menor (6.ª m)', 'm6', TRUE, 'Exacto. Por la regla 9 - 3 = 6 y cambio de cualidad Mayor → menor, la inversión de una 3.ªM es una 6.ªm.', NULL),
  ('A_T4_1B', 'Q_T4_1', 'Sexta Mayor (6.ª M)', 'M6', FALSE, 'El número es correcto (9 - 3 = 6), pero olvidaste invertir la cualidad: Mayor siempre cambia a menor (solo Justa permanece Justa).', 'C_T4_INTERVALS_MODES'),
  ('A_T4_1C', 'Q_T4_1', 'Quinta Justa (5.ª J)', 'P5', FALSE, 'La 5.ªJ se invierte en 4.ªJ (9 - 5 = 4). Para una 3.ªM aplica 9 - 3 = 6 y cambia Mayor → menor.', 'C_T4_INTERVALS_MODES'),

  ('A_T5_1A', 'Q_T5_1', 'Desciende 1 semitono (Do → Si) y pasa a ser la 3.ª de G7', 'SEMITONE_DOWN', TRUE, 'Excelente enlace de voces: el Fa (3.ª de Dm7) se mantiene como nota común (7.ª de G7) mientras el Do baja a Si.', NULL),
  ('A_T5_1B', 'Q_T5_1', 'Se mantiene como nota común en G7', 'COMMON_TONE', FALSE, 'Do es nota a evitar (4.ª justa) sobre G7; la nota común entre Dm7 y G7 es Fa (3.ª de Dm7 → 7.ª de G7).', 'C_T5_CHORDS_VOICINGS'),
  ('A_T5_1C', 'Q_T5_1', 'Salta una 4.ª justa hacia Sol', 'LEAP_P4', FALSE, 'La continuidad armónica evita saltos innecesarios: la 7.ª del IIm7 resuelve suavemente por semitono descendente hacia la 3.ª del V7.', 'C_T5_CHORDS_VOICINGS'),

  ('A_T6_1A', 'Q_T6_1', 'Flecha punteada (Sustituto Tritonal: comparte Fa y Si/Dob con G7)', 'DASHED_TRITONE', TRUE, 'Exacto. La flecha punteada indica resolución descendente por semitono (subV7 → I) compartiendo el mismo tritono guía que el V7.', NULL),
  ('A_T6_1B', 'Q_T6_1', 'Flecha entera (resolución de 5.ª justa descendente)', 'SOLID_P5', FALSE, 'La flecha entera se reserva para movimiento de fundamental por 5.ª justa descendente (ej. G7 → Cmaj7). De Db7 a Cmaj7 hay semitono: flecha punteada.', 'C_T6_FUNCTIONAL_SURGERY'),
  ('A_T6_1C', 'Q_T6_1', 'Corchete de IIm7 relativo', 'BRACKET_IIM7', FALSE, 'El corchete une un IIm7 con su dominante (Dm7–G7). Db7 es un dominante sustituto tritonal hacia Cmaj7 (flecha punteada).', 'C_T5_CHORDS_VOICINGS'),

  ('A_T7_1A', 'Q_T7_1', 'Lidia b7 (Db–Eb–F–G–Ab–Bb–Cb)', 'LYDIAN_B7', TRUE, 'Exacto. Lidia b7 incluye la nota Sol (#11 de Db7, 5.ª diatónica de Do Mayor) y evita notas chocantes, quedando 100% en verde.', NULL),
  ('A_T7_1B', 'Q_T7_1', 'Mixolidia estándar (con 4.ª justa Gb)', 'MIXOLYDIAN', FALSE, 'La 4.ª justa (Gb) sobre Db7 crea una novena menor disonante con la 3.ª (F) y choca con la tonalidad de Do Mayor; Lidia b7 eleva ese grado a G (#11).', 'C_T7_CHORD_SCALE_DAW'),
  ('A_T7_1C', 'Q_T7_1', 'Locria #2 (semidisminuida)', 'LOCRIAN_SHARP2', FALSE, 'Locria #2 se usa sobre acordes m7b5 (como IIm7b5 en menor), no sobre dominantes sustitutos tritonales (7).', 'C_T6_FUNCTIONAL_SURGERY')
ON CONFLICT (id) DO NOTHING;
