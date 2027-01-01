export interface CourseRecord {
  id: string;
  code: string;
  title: string;
  subtitle: string;
  description: string;
  pedagogyFocus: string[];
  displayOrder: number;
  colorHex: string;
}

export interface ConceptRecord {
  id: string;
  courseId: string;
  title: string;
  conceptWhat: string;
  conceptPractice: string;
  difficultyTier: number;
  graphX: number;
  graphY: number;
}

export interface ConceptEdgeRecord {
  sourceConceptId: string;
  targetConceptId: string;
  edgeRole: 'prerequisite' | 'lateral' | 'instrument_bridge' | 'remedial';
  weight: number;
  explanationEs: string;
}

export interface QuestionRecord {
  id: string;
  conceptId: string;
  promptEs: string;
  tonalKey: string;
  gameMode: string;
  competency: 'ear_singing' | 'chunk_reading' | 'repertoire_analysis' | 'instrumental_practice';
  contextMode: string;
  difficulty: number;
  graphHintEs: string;
  musicalStimulus: Record<string, unknown>;
  answers: Array<{
    id: string;
    labelEs: string;
    valueCode: string;
    isCorrect: boolean;
    explanationEs: string;
    remedialConceptId: string | null;
  }>;
}

export const COURSES_SEED: CourseRecord[] = [
  {
    id: 'T0',
    code: 'T0',
    title: 'Acústica, Serie Armónica y Ergonomía',
    subtitle: 'Física del sonido, parciales y alineación corporal',
    description:
      'Diferencia entre sonido musical y ruido; vibración, frecuencia (Hz, La=440), serie armónica (concomitantes) como base de tensión melodía–acorde y ergonomía.',
    pedagogyFocus: ['Willems', 'Dalcroze'],
    displayOrder: 0,
    colorHex: '#0F766E',
  },
  {
    id: 'T1',
    code: 'T1',
    title: 'Oído Interno, Audiación y Do Móvil',
    subtitle: 'Sound before Sight en contexto tonal y métrico',
    description:
      'Escuchar y comprender en contexto tonal (modo y nota de reposo) antes de leer. Solfeo relativo (Do móvil con sílabas cromáticas) y fononimia.',
    pedagogyFocus: ['Edwin Gordon (MLT)', 'Kodály', 'Willems'],
    displayOrder: 1,
    colorHex: '#0284C7',
  },
  {
    id: 'T2',
    code: 'T2',
    title: 'Lectura Multiclave y Transporte',
    subtitle: '7 claves por Do central, chunking y look ahead',
    description:
      'Las 7 claves conectadas por el Do central (Sol y Fa en 4.ª), percepción por bloques (chunking), look ahead, tablatura híbrida y 3 vías de transporte.',
    pedagogyFocus: ['Kodály', 'Suzuki'],
    displayOrder: 2,
    colorHex: '#4F46E5',
  },
  {
    id: 'T3',
    code: 'T3',
    title: 'Ritmo, Métrica y Polirritmia',
    subtitle: 'Macropulso, compases compuestos y ritmo armónico',
    description:
      'Macropulso/micropulso, compases simples vs. compuestos (x3 / x2 con puntillo), síncopa, ritmo armónico, hemiola, modulación métrica y Fibonacci.',
    pedagogyFocus: ['Edwin Gordon (MLT)', 'Dalcroze', 'Orff'],
    displayOrder: 3,
    colorHex: '#7C3AED',
  },
  {
    id: 'T4',
    code: 'T4',
    title: 'Escalas, Armaduras, Intervalos y Modos',
    subtitle: '12 escalas, 3 enarmonías, inversión 9-n y 7 modos',
    description:
      '12 escalas mayores prácticas (Si/Dob, Fa#/Solb, Do#/Reb), 3 menores, intervalos por armadura e inversión (9-n), 7 modos griegos, alterados y simétricos.',
    pedagogyFocus: ['Edwin Gordon (MLT)', 'Kodály', 'Orff'],
    displayOrder: 4,
    colorHex: '#DB2777',
  },
  {
    id: 'T5',
    code: 'T5',
    title: 'Acordes, Voces y Contrapunto',
    subtitle: 'Tríadas, cuatríadas, continuidad armónica y cuartal',
    description:
      'Tríadas y 7 cuatríadas diatónicas, inversiones, continuidad armónica (notas comunes), Piano Complementario, cuartal/quintal e híbridos (V7sus4).',
    pedagogyFocus: ['Orff', 'Suzuki'],
    displayOrder: 5,
    colorHex: '#D97706',
  },
  {
    id: 'T6',
    code: 'T6',
    title: 'Armonía Funcional y Rearmonización',
    subtitle: 'T/S/D, cadencias, dominantes secundarios y cirugía',
    description:
      'Tónica, subdominante, dominante, cadencias, dominantes secundarios/extensión, IIm7 relativos, intercambio modal (SDM) y cirugía armónica en 4 pasos.',
    pedagogyFocus: ['Edwin Gordon (MLT)', 'Berklee'],
    displayOrder: 6,
    colorHex: '#059669',
  },
  {
    id: 'T7',
    code: 'T7',
    title: 'Escala–Acorde, Arreglos, Historia y DAW',
    subtitle: 'Tensiones disponibles, semáforo modal y MIDI/MusicXML',
    description:
      'Tensiones disponibles (9, 11, 13 y alteradas), escalas exactas (Mixolidia, Lidia b7, Locria #2, Frigia, Alterada), arreglos para combo y exportación MIDI.',
    pedagogyFocus: ['Berklee', 'Orff'],
    displayOrder: 7,
    colorHex: '#0D9488',
  },
];

export const CONCEPTS_SEED: ConceptRecord[] = [
  {
    id: 'C_T0_HARMONICS',
    courseId: 'T0',
    title: 'Serie Armónica y Concomitantes',
    conceptWhat:
      'Los parciales naturales (1:1, 2:1, 3:2, 5:4, 7:4) originan la resonancia tonal, la Entonación Justa y la tensión melodía–acorde.',
    conceptPractice:
      'Aísla parciales 1–16 sobre Do2 y contrasta 12-TET frente a 5-Limit JI y 7-Limit JI.',
    difficultyTier: 1,
    graphX: 0.08,
    graphY: 0.25,
  },
  {
    id: 'C_T0_ERGONOMICS',
    courseId: 'T0',
    title: 'Ergonomía, Postura y Apoyo',
    conceptWhat:
      'Alineación de columna, hombros libres, muñeca neutra en instrumento y apoyo diafragmático elástico.',
    conceptPractice: 'Checklist anatómico previo a cada micro-rutina de 10 minutos.',
    difficultyTier: 1,
    graphX: 0.08,
    graphY: 0.68,
  },
  {
    id: 'C_T1_AUDIATION',
    courseId: 'T1',
    title: 'Audiación y Centro Tonal (Do Móvil)',
    conceptWhat:
      'Oír internamente la tónica y las tendencias de cada grado en contexto modal antes de leer símbolos.',
    conceptPractice: 'Cadencia I–IV–V–I o Drone a -22 dB; cantar patrones con sílabas Do Móvil.',
    difficultyTier: 1,
    graphX: 0.22,
    graphY: 0.28,
  },
  {
    id: 'C_T1_VOCAL_DRILLS',
    courseId: 'T1',
    title: '5 Drills Vocales sobre Drone',
    conceptWhat:
      'Coordinación oído–voz medida en cents (±50c acierto, ±25c precisión) separando percepción y control motor.',
    conceptPractice:
      'Hum and hold, Slide to the target, Wrong on purpose, Silent first y Echo patterns (C3–G3 / A3–E4).',
    difficultyTier: 2,
    graphX: 0.22,
    graphY: 0.72,
  },
  {
    id: 'C_T2_MULTICLEF',
    courseId: 'T2',
    title: 'Do Central, Chunking y Look Ahead',
    conceptWhat:
      'Las 7 claves conectadas por Do4, percepción por bloques y lectura anticipada ocultando el compás activo.',
    conceptPractice: 'Gran Pentagrama con ocultamiento de compás activo y puente al teclado.',
    difficultyTier: 2,
    graphX: 0.36,
    graphY: 0.26,
  },
  {
    id: 'C_T2_CAGED_BRIDGE',
    courseId: 'T2',
    title: 'Mástil CAGED, Landmarks y Tab Híbrida',
    conceptWhat:
      '7 pasos relacionales: cuerdas al aire, 6ª/5ª, trastes 3-5-7-9-12, octavas, zonas 0-5/5-9/9-12 y 5 formas CAGED.',
    conceptPractice: 'Exploración sincronizada entre diapasón CAGED, tablatura híbrida y clave de Sol.',
    difficultyTier: 2,
    graphX: 0.36,
    graphY: 0.70,
  },
  {
    id: 'C_T3_RHYTHM_METER',
    courseId: 'T3',
    title: 'Binario/Ternario y Compases Compuestos',
    conceptWhat:
      'Macropulso vs. micropulso, conversión simple→compuesto (x3/x2 puntillo) y ritmo armónico.',
    conceptPractice: 'Contraste auditivo binario/ternario y ubicación de IIm7 en partes fuertes.',
    difficultyTier: 2,
    graphX: 0.50,
    graphY: 0.22,
  },
  {
    id: 'C_T4_SCALES_KEYS',
    courseId: 'T4',
    title: '12 Escalas, 3 Enarmonías y Reparador',
    conceptWhat:
      'Círculo de Quintas práctico (Si/Dob, Fa#/Solb, Do#/Reb) y 3 menores (natural, armónica 1T½, melódica).',
    conceptPractice: 'Reparador de escalas (alterar nota derecha) y rotación tonal automática.',
    difficultyTier: 2,
    graphX: 0.52,
    graphY: 0.64,
  },
  {
    id: 'C_T4_INTERVALS_MODES',
    courseId: 'T4',
    title: 'Intervalos (9 - n) y 7 Modos Griegos',
    conceptWhat:
      'Cálculo por armadura, inversión (9 - n), función del intervalo y color de los 7 modos sobre pedal.',
    conceptPractice: 'Cálculo relámpago de inversiones e improvisación modal sobre drone.',
    difficultyTier: 3,
    graphX: 0.65,
    graphY: 0.34,
  },
  {
    id: 'C_T5_CHORDS_VOICINGS',
    courseId: 'T5',
    title: 'Cuatríadas Diatónicas y Continuidad',
    conceptWhat:
      'Maj7, m7, 7 y m7b5, inversiones cerradas/abiertas, notas comunes y Piano Complementario.',
    conceptPractice: 'Enlaces II–V–I manteniendo notas comunes entre teclado y formas CAGED.',
    difficultyTier: 3,
    graphX: 0.72,
    graphY: 0.72,
  },
  {
    id: 'C_T6_FUNCTIONAL_SURGERY',
    courseId: 'T6',
    title: 'Cirugía Armónica y Sustituto Tritonal',
    conceptWhat:
      'Análisis en 4 pasos: grados, flechas enteras (5ªJ), punteadas (subV7), IIm7 relativos e intercambio modal.',
    conceptPractice: 'Cirugía interactiva sobre lead sheets de jazz, blues, pop y latin.',
    difficultyTier: 4,
    graphX: 0.84,
    graphY: 0.34,
  },
  {
    id: 'C_T7_CHORD_SCALE_DAW',
    courseId: 'T7',
    title: 'Semáforo Escala–Acorde y DAW/MIDI',
    conceptWhat:
      'Tensiones disponibles (9, 11, 13 y alteradas), escalas exactas (Lidia b7, Alterada) y exportación DAW.',
    conceptPractice: 'Semáforo sobre Piano Roll y exportación directa en MIDI (.mid) y MusicXML.',
    difficultyTier: 5,
    graphX: 0.93,
    graphY: 0.64,
  },
];

export const CONCEPT_EDGES_SEED: ConceptEdgeRecord[] = [
  {
    sourceConceptId: 'C_T0_HARMONICS',
    targetConceptId: 'C_T1_AUDIATION',
    edgeRole: 'prerequisite',
    weight: 1.0,
    explanationEs: 'La serie armónica fundamenta la estabilidad de tónica y 5ª justa en la audiación.',
  },
  {
    sourceConceptId: 'C_T0_ERGONOMICS',
    targetConceptId: 'C_T1_VOCAL_DRILLS',
    edgeRole: 'prerequisite',
    weight: 0.9,
    explanationEs: 'La postura y apoyo previenen desvíos flat/sharp durante el canto sobre drone.',
  },
  {
    sourceConceptId: 'C_T1_AUDIATION',
    targetConceptId: 'C_T2_MULTICLEF',
    edgeRole: 'prerequisite',
    weight: 1.0,
    explanationEs: 'Sound before Sight: interiorizar el sonido antes de leerlo en el Gran Pentagrama.',
  },
  {
    sourceConceptId: 'C_T1_AUDIATION',
    targetConceptId: 'C_T4_SCALES_KEYS',
    edgeRole: 'prerequisite',
    weight: 1.0,
    explanationEs: 'El oído en Do Móvil da sentido musical a las 12 armaduras del Círculo de Quintas.',
  },
  {
    sourceConceptId: 'C_T1_AUDIATION',
    targetConceptId: 'C_T1_VOCAL_DRILLS',
    edgeRole: 'lateral',
    weight: 0.85,
    explanationEs: 'Cantar sobre drone a -22 dB consolida la audiación con coordinación motora vocal.',
  },
  {
    sourceConceptId: 'C_T2_MULTICLEF',
    targetConceptId: 'C_T2_CAGED_BRIDGE',
    edgeRole: 'instrument_bridge',
    weight: 0.9,
    explanationEs: 'La tablatura híbrida une las zonas del mástil con la lectura en clave de Sol.',
  },
  {
    sourceConceptId: 'C_T2_CAGED_BRIDGE',
    targetConceptId: 'C_T5_CHORDS_VOICINGS',
    edgeRole: 'instrument_bridge',
    weight: 0.95,
    explanationEs: 'Puente instrumental: cada forma móvil CAGED se traduce a Piano Complementario.',
  },
  {
    sourceConceptId: 'C_T3_RHYTHM_METER',
    targetConceptId: 'C_T6_FUNCTIONAL_SURGERY',
    edgeRole: 'lateral',
    weight: 0.8,
    explanationEs: 'El ritmo armónico posiciona el IIm7 relativo en partes fuertes antes del V7.',
  },
  {
    sourceConceptId: 'C_T4_SCALES_KEYS',
    targetConceptId: 'C_T4_INTERVALS_MODES',
    edgeRole: 'prerequisite',
    weight: 1.0,
    explanationEs: 'Las armaduras aceleran el cálculo de intervalos e inversión 9 - n.',
  },
  {
    sourceConceptId: 'C_T4_INTERVALS_MODES',
    targetConceptId: 'C_T5_CHORDS_VOICINGS',
    edgeRole: 'prerequisite',
    weight: 1.0,
    explanationEs: 'La 3ª define el modo y la 7ª determina la función de cada cuatríada.',
  },
  {
    sourceConceptId: 'C_T5_CHORDS_VOICINGS',
    targetConceptId: 'C_T6_FUNCTIONAL_SURGERY',
    edgeRole: 'prerequisite',
    weight: 1.0,
    explanationEs: 'Las notas guía (3ª y 7ª) revelan dominantes secundarios y sustitutos tritonales.',
  },
  {
    sourceConceptId: 'C_T6_FUNCTIONAL_SURGERY',
    targetConceptId: 'C_T7_CHORD_SCALE_DAW',
    edgeRole: 'prerequisite',
    weight: 1.0,
    explanationEs: 'La función armónica define qué tensiones quedan en verde en el semáforo modal.',
  },
  {
    sourceConceptId: 'C_T6_FUNCTIONAL_SURGERY',
    targetConceptId: 'C_T5_CHORDS_VOICINGS',
    edgeRole: 'remedial',
    weight: 1.0,
    explanationEs: 'Ruta remedial: repasa el tritono (3ª y 7ª) en cuatríadas dominantes.',
  },
  {
    sourceConceptId: 'C_T5_CHORDS_VOICINGS',
    targetConceptId: 'C_T4_INTERVALS_MODES',
    edgeRole: 'remedial',
    weight: 1.0,
    explanationEs: 'Ruta remedial: refuerza el cálculo de intervalos por inversión 9 - n.',
  },
  {
    sourceConceptId: 'C_T4_INTERVALS_MODES',
    targetConceptId: 'C_T1_AUDIATION',
    edgeRole: 'remedial',
    weight: 1.0,
    explanationEs: 'Ruta remedial: vuelve a cantar el color modal sobre nota pedal (drone).',
  },
  {
    sourceConceptId: 'C_T7_CHORD_SCALE_DAW',
    targetConceptId: 'C_T6_FUNCTIONAL_SURGERY',
    edgeRole: 'remedial',
    weight: 1.0,
    explanationEs: 'Ruta remedial: confirma primero la flecha funcional del dominante antes de elegir escala.',
  },
];

export const QUESTIONS_SEED: QuestionRecord[] = [
  {
    id: 'Q_T0_1',
    conceptId: 'C_T0_HARMONICS',
    promptEs:
      'Al aislar el 5.º parcial (proporción 5:4) sobre una fundamental Do, ¿qué intervalo en Entonación Justa aparece?',
    tonalKey: 'C',
    gameMode: 'ear_singing',
    competency: 'ear_singing',
    contextMode: 'drone_22db',
    difficulty: 0.35,
    graphHintEs:
      'Parciales: 1=Fund, 2=8ª, 3=5ªJ (3:2), 4=8ª, 5=3ªM pura (-13.7 cents frente a 12-TET).',
    musicalStimulus: { midiNotes: [48, 60, 67, 72, 76], playAs: 'arpeggio' },
    answers: [
      {
        id: 'A_T0_1A',
        labelEs: 'Tercera Mayor justa (Mi, -13.7 cents vs 12-TET)',
        valueCode: 'M3_JI',
        isCorrect: true,
        explanationEs:
          'Exacto. El 5.º parcial tiene proporción 5:4 y produce una 3.ª Mayor resonante sin batimientos.',
        remedialConceptId: null,
      },
      {
        id: 'A_T0_1B',
        labelEs: 'Quinta Justa (Sol, proporción 3:2)',
        valueCode: 'P5_JI',
        isCorrect: false,
        explanationEs:
          'La 5.ª Justa es el 3.er parcial (3:2). El 5.º parcial (5:4) corresponde a la 3.ª Mayor (Mi).',
        remedialConceptId: 'C_T0_HARMONICS',
      },
      {
        id: 'A_T0_1C',
        labelEs: 'Séptima menor armónica (Sib, proporción 7:4)',
        valueCode: 'm7_JI',
        isCorrect: false,
        explanationEs:
          '7:4 es el 7.º parcial (clave en 7-Limit JI y blues). El 5.º parcial es 5:4 (3.ª Mayor).',
        remedialConceptId: 'C_T0_HARMONICS',
      },
    ],
  },
  {
    id: 'Q_T1_1',
    conceptId: 'C_T1_AUDIATION',
    promptEs:
      'Tras la cadencia preparatoria I–IV–V–I en Do Mayor, suena el grado sensible que pide resolver medio tono arriba. ¿Qué sílaba de Do Móvil es?',
    tonalKey: 'C',
    gameMode: 'ear_singing',
    competency: 'ear_singing',
    contextMode: 'cadence_I_IV_V_I',
    difficulty: 0.4,
    graphHintEs: 'En Do Móvil, el 7.º grado mayor tiene fuerte atracción ascendente hacia Do.',
    musicalStimulus: {
      cadence: [
        [60, 64, 67],
        [60, 65, 69],
        [59, 62, 67],
        [60, 64, 67],
      ],
      targetMidi: 71,
    },
    answers: [
      {
        id: 'A_T1_1A',
        labelEs: 'Ti (7.º grado sensible)',
        valueCode: 'TI',
        isCorrect: true,
        explanationEs: 'Correcto. Ti genera la máxima atracción ascendente de semitono hacia Do.',
        remedialConceptId: null,
      },
      {
        id: 'A_T1_1B',
        labelEs: 'Fa (4.º grado subdominante)',
        valueCode: 'FA',
        isCorrect: false,
        explanationEs: 'Fa tiende a resolver descendiendo medio tono hacia Mi, no ascendiendo a Do.',
        remedialConceptId: 'C_T1_AUDIATION',
      },
      {
        id: 'A_T1_1C',
        labelEs: 'Sol (5.º grado dominante)',
        valueCode: 'SOL',
        isCorrect: false,
        explanationEs: 'Sol es la dominante (parcial 3); la sensible de semitono hacia Do es Ti.',
        remedialConceptId: 'C_T1_AUDIATION',
      },
    ],
  },
  {
    id: 'Q_T2_1',
    conceptId: 'C_T2_CAGED_BRIDGE',
    promptEs:
      'En guitarra estándar (E-A-D-G-B-E), ¿en qué par de cuerdas cambia la "Regla del Traste 5" al traste 4?',
    tonalKey: 'E',
    gameMode: 'chunk_reading',
    competency: 'instrumental_practice',
    contextMode: 'anchor_c',
    difficulty: 0.45,
    graphHintEs: 'Entre Sol (3.ª) y Si (2.ª) hay una 3.ª Mayor (4 semitonos), no una 4.ª Justa.',
    musicalStimulus: { midiNotes: [55, 59] },
    answers: [
      {
        id: 'A_T2_1A',
        labelEs: 'Entre 3.ª cuerda (Sol) y 2.ª cuerda (Si)',
        valueCode: 'G_TO_B',
        isCorrect: true,
        explanationEs:
          'Exacto. Esa asimetría de 3.ª Mayor explica el desplazamiento de +1 traste en todas las octavas y formas CAGED.',
        remedialConceptId: null,
      },
      {
        id: 'A_T2_1B',
        labelEs: 'Entre 2.ª cuerda (Si) y 1.ª cuerda (Mi)',
        valueCode: 'B_TO_E',
        isCorrect: false,
        explanationEs: 'De Si a Mi hay 4.ª Justa (traste 5). El ajuste ocurre entre 3.ª (Sol) y 2.ª (Si).',
        remedialConceptId: 'C_T2_CAGED_BRIDGE',
      },
      {
        id: 'A_T2_1C',
        labelEs: 'Entre 5.ª cuerda (La) y 4.ª cuerda (Re)',
        valueCode: 'A_TO_D',
        isCorrect: false,
        explanationEs: 'Las cuerdas 6ª-5ª-4ª-3ª se afinan por 4.ª Justa (traste 5).',
        remedialConceptId: 'C_T2_CAGED_BRIDGE',
      },
    ],
  },
  {
    id: 'Q_T3_1',
    conceptId: 'C_T3_RHYTHM_METER',
    promptEs:
      'Aplicando la conversión simple → compuesto (numerador ×3, denominador ×2), ¿qué compás compuesto equivale al 2/4?',
    tonalKey: 'C',
    gameMode: 'chunk_reading',
    competency: 'chunk_reading',
    contextMode: 'solo',
    difficulty: 0.45,
    graphHintEs: '2×3 = 6 corcheas agrupadas en 2 macropulsos de negra con puntillo.',
    musicalStimulus: { beats: 6, subdivision: 3 },
    answers: [
      {
        id: 'A_T3_1A',
        labelEs: '6/8 (dos pulsos de negra con puntillo)',
        valueCode: '6_8',
        isCorrect: true,
        explanationEs: 'Correcto: mantiene 2 macropulsos binarios pero con micropulso ternario (3 corcheas).',
        remedialConceptId: null,
      },
      {
        id: 'A_T3_1B',
        labelEs: '3/4 (tres pulsos de negra)',
        valueCode: '3_4',
        isCorrect: false,
        explanationEs: '3/4 es un compás simple ternario (división binaria), no un compás compuesto.',
        remedialConceptId: 'C_T3_RHYTHM_METER',
      },
      {
        id: 'A_T3_1C',
        labelEs: '9/8 (tres pulsos de negra con puntillo)',
        valueCode: '9_8',
        isCorrect: false,
        explanationEs: '9/8 equivale a 3/4 (3×3=9). Para 2/4 corresponde 6/8.',
        remedialConceptId: 'C_T3_RHYTHM_METER',
      },
    ],
  },
  {
    id: 'Q_T4_1',
    conceptId: 'C_T4_INTERVALS_MODES',
    promptEs:
      'Usando la inversión relámpago (9 - n) e intercambio Mayor ↔ menor, ¿en qué se invierte una 3.ª Mayor?',
    tonalKey: 'C',
    gameMode: 'chord_lab',
    competency: 'repertoire_analysis',
    contextMode: 'drone_22db',
    difficulty: 0.55,
    graphHintEs: '9 - 3 = 6, y la cualidad Mayor se invierte a menor.',
    musicalStimulus: { midiNotes: [60, 64, 72] },
    answers: [
      {
        id: 'A_T4_1A',
        labelEs: 'Sexta menor (6.ª m)',
        valueCode: 'm6',
        isCorrect: true,
        explanationEs: 'Exacto: 9 - 3 = 6 y Mayor cambia a menor. Do–Mi invertido es Mi–Do (6.ªm).',
        remedialConceptId: null,
      },
      {
        id: 'A_T4_1B',
        labelEs: 'Sexta Mayor (6.ª M)',
        valueCode: 'M6',
        isCorrect: false,
        explanationEs: 'El número 6 es correcto, pero solo los intervalos Justos conservan su cualidad; Mayor pasa a menor.',
        remedialConceptId: 'C_T4_INTERVALS_MODES',
      },
      {
        id: 'A_T4_1C',
        labelEs: 'Quinta Justa (5.ª J)',
        valueCode: 'P5',
        isCorrect: false,
        explanationEs: 'La 5.ªJ se invierte en 4.ªJ (9 - 5 = 4). Para 3.ªM aplica 9 - 3 = 6.',
        remedialConceptId: 'C_T4_INTERVALS_MODES',
      },
    ],
  },
  {
    id: 'Q_T5_1',
    conceptId: 'C_T5_CHORDS_VOICINGS',
    promptEs:
      'En el enlace II–V–I (Dm7 → G7 → Cmaj7), ¿qué movimiento de continuidad armónica hace la 7.ª de Dm7 (Do) al pasar a G7?',
    tonalKey: 'C',
    gameMode: 'chord_lab',
    competency: 'instrumental_practice',
    contextMode: 'cadence_I_IV_V_I',
    difficulty: 0.62,
    graphHintEs: 'La 3.ª de Dm7 (Fa) queda común como 7.ª de G7, y la 7.ª (Do) desciende un semitono.',
    musicalStimulus: {
      chords: [
        [62, 65, 69, 72],
        [62, 65, 67, 71],
        [60, 64, 67, 71],
      ],
    },
    answers: [
      {
        id: 'A_T5_1A',
        labelEs: 'Desciende 1 semitono (Do → Si) y se vuelve la 3.ª de G7',
        valueCode: 'SEMITONE_DOWN',
        isCorrect: true,
        explanationEs: 'Enlace perfecto de notas guía: Fa se mantiene común y Do baja a Si.',
        remedialConceptId: null,
      },
      {
        id: 'A_T5_1B',
        labelEs: 'Se mantiene como nota común en G7',
        valueCode: 'COMMON_TONE',
        isCorrect: false,
        explanationEs: 'Do es nota a evitar sobre G7; la nota común real es Fa (3.ª de Dm7 → 7.ª de G7).',
        remedialConceptId: 'C_T5_CHORDS_VOICINGS',
      },
      {
        id: 'A_T5_1C',
        labelEs: 'Salta una 4.ª justa hacia Sol',
        valueCode: 'LEAP_P4',
        isCorrect: false,
        explanationEs: 'La continuidad armónica prioriza enlaces por semitono y notas comunes en Piano Complementario.',
        remedialConceptId: 'C_T5_CHORDS_VOICINGS',
      },
    ],
  },
  {
    id: 'Q_T6_1',
    conceptId: 'C_T6_FUNCTIONAL_SURGERY',
    promptEs:
      'En Cirugía Armónica sobre Dm7 → Db7 → Cmaj7, ¿qué flecha conecta Db7 con Cmaj7 y por qué?',
    tonalKey: 'C',
    gameMode: 'harmonic_surgery',
    competency: 'repertoire_analysis',
    contextMode: 'cadence_I_IV_V_I',
    difficulty: 0.72,
    graphHintEs: 'Db7 comparte el mismo tritono guía (Fa y Si/Dob) que G7.',
    musicalStimulus: {
      chords: [
        [62, 65, 69, 72],
        [61, 65, 68, 71],
        [60, 64, 67, 71],
      ],
    },
    answers: [
      {
        id: 'A_T6_1A',
        labelEs: 'Flecha punteada (Sustituto Tritonal: comparte Fa y Si/Dob con G7)',
        valueCode: 'DASHED_TRITONE',
        isCorrect: true,
        explanationEs:
          'Exacto. La flecha punteada marca la resolución por semitono descendente del sustituto tritonal (subV7 → I).',
        remedialConceptId: null,
      },
      {
        id: 'A_T6_1B',
        labelEs: 'Flecha entera (resolución de 5.ª justa descendente)',
        valueCode: 'SOLID_P5',
        isCorrect: false,
        explanationEs:
          'La flecha entera es para resoluciones de 5.ª justa (G7 → Cmaj7). De Db7 a Cmaj7 hay semitono: flecha punteada.',
        remedialConceptId: 'C_T6_FUNCTIONAL_SURGERY',
      },
      {
        id: 'A_T6_1C',
        labelEs: 'Corchete de IIm7 relativo',
        valueCode: 'BRACKET_IIM7',
        isCorrect: false,
        explanationEs: 'El corchete une un IIm7 con su dominante; Db7 es un dominante sustituto hacia tónica.',
        remedialConceptId: 'C_T5_CHORDS_VOICINGS',
      },
    ],
  },
  {
    id: 'Q_T7_1',
    conceptId: 'C_T7_CHORD_SCALE_DAW',
    promptEs:
      'Sobre un sustituto tritonal (Db7 → Cmaj7), ¿qué escala en verde del Semáforo Escala–Acorde preserva la #11 diatónica?',
    tonalKey: 'C',
    gameMode: 'combo_routine',
    competency: 'repertoire_analysis',
    contextMode: 'drone_22db',
    difficulty: 0.8,
    graphHintEs: 'La 4.ª aumentada de Db es Sol (5.ª diatónica de Do Mayor).',
    musicalStimulus: { midiNotes: [61, 63, 65, 67, 68, 70, 71] },
    answers: [
      {
        id: 'A_T7_1A',
        labelEs: 'Lidia b7 (Db–Eb–F–G–Ab–Bb–Cb)',
        valueCode: 'LYDIAN_B7',
        isCorrect: true,
        explanationEs:
          'Exacto. Lidia b7 aporta 9, #11 (Sol) y 13 en verde sin notas a evitar respecto a Do Mayor.',
        remedialConceptId: null,
      },
      {
        id: 'A_T7_1B',
        labelEs: 'Mixolidia estándar (con 4.ª justa Gb)',
        valueCode: 'MIXOLYDIAN',
        isCorrect: false,
        explanationEs: 'Gb genera disonancia de b9 contra la 3.ª (F) y choca con Do Mayor; Lidia b7 la eleva a G (#11).',
        remedialConceptId: 'C_T7_CHORD_SCALE_DAW',
      },
      {
        id: 'A_T7_1C',
        labelEs: 'Locria #2 (semidisminuida)',
        valueCode: 'LOCRIAN_SHARP2',
        isCorrect: false,
        explanationEs: 'Locria #2 corresponde a acordes m7b5 (IIm7b5 en menor), no a dominantes subV7.',
        remedialConceptId: 'C_T6_FUNCTIONAL_SURGERY',
      },
    ],
  },
];
