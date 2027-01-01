import 'dart:math' as math;

enum TuningSystem {
  tet12('12-TET', 'Temperamento Igual (12-TET)'),
  ji5Limit('5-Limit-JI', 'Entonación Justa 5-Limit'),
  ji7Limit('7-Limit-JI', 'Entonación Justa 7-Limit');

  final String code;
  final String labelEs;
  const TuningSystem(this.code, this.labelEs);
}

enum ContextAuditoryMode {
  cadence('cadence_I_IV_V_I', 'Cadencia I–IV–V–I'),
  anchorC('anchor_c', 'Anchor Do (C4)'),
  drone22('drone_22db', 'Drone -22 dB'),
  solo('solo', 'Solo');

  final String code;
  final String labelEs;
  const ContextAuditoryMode(this.code, this.labelEs);
}

enum ClefType {
  treble('Clave de Sol (2.ª)', 'G', 60),
  bass('Clave de Fa (4.ª)', 'F', 60),
  alto('Clave de Do (3.ª)', 'C3', 60),
  tenor('Clave de Do (4.ª)', 'C4', 60),
  soprano('Clave de Do (1.ª)', 'C1', 60),
  mezzo('Clave de Do (2.ª)', 'C2', 60),
  baritone('Clave de Fa (3.ª)', 'F3', 60);

  final String labelEs;
  final String symbol;
  final int middleCMidi;
  const ClefType(this.labelEs, this.symbol, this.middleCMidi);
}

class KeySignatureInfo {
  final int fifthsIndex; // 0..11 around Circle of Fifths
  final int pitchClass; // 0=C .. 11=B
  final String majorLabel;
  final String? enharmonicMajorLabel;
  final String relativeMinorLabel;
  final String? enharmonicMinorLabel;
  final int sharpsOrFlats; // positive=sharps, negative=flats
  final int? enharmonicAccidentals;

  const KeySignatureInfo({
    required this.fifthsIndex,
    required this.pitchClass,
    required this.majorLabel,
    this.enharmonicMajorLabel,
    required this.relativeMinorLabel,
    this.enharmonicMinorLabel,
    required this.sharpsOrFlats,
    this.enharmonicAccidentals,
  });

  String displayMajor(bool preferFlats) {
    if (preferFlats && enharmonicMajorLabel != null) return enharmonicMajorLabel!;
    return majorLabel;
  }

  String displayMinor(bool preferFlats) {
    if (preferFlats && enharmonicMinorLabel != null) return enharmonicMinorLabel!;
    return relativeMinorLabel;
  }

  int displayAccidentals(bool preferFlats) {
    if (preferFlats && enharmonicAccidentals != null) return enharmonicAccidentals!;
    return sharpsOrFlats;
  }
}

class DiatonicChordInfo {
  final int degree; // 1..7
  final String roman;
  final String symbol;
  final String functionTag; // T, S, D
  final List<int> midiNotes;
  final String recommendedScale;
  final List<String> availableTensions;
  final List<String> avoidNotes;

  const DiatonicChordInfo({
    required this.degree,
    required this.roman,
    required this.symbol,
    required this.functionTag,
    required this.midiNotes,
    required this.recommendedScale,
    required this.availableTensions,
    required this.avoidNotes,
  });
}

class MusicTheory {
  static const List<String> noteNamesSharp = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];
  static const List<String> noteNamesFlat = [
    'C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B'
  ];
  static const List<String> spanishNames = [
    'Do', 'Do#/Reb', 'Re', 'Re#/Mib', 'Mi', 'Fa', 'Fa#/Solb', 'Sol', 'Sol#/Lab', 'La', 'La#/Sib', 'Si'
  ];
  static const List<String> movableDoChromatic = [
    'Do', 'Di', 'Re', 'Ri', 'Mi', 'Fa', 'Fi', 'Sol', 'Si', 'La', 'Li', 'Ti'
  ];

  /// 12 escalas mayores prácticas + las 3 enarmonías (Si/Dob, Fa#/Solb, Do#/Reb)
  static const List<KeySignatureInfo> circleOfFifths = [
    KeySignatureInfo(fifthsIndex: 0, pitchClass: 0, majorLabel: 'C', relativeMinorLabel: 'Am', sharpsOrFlats: 0),
    KeySignatureInfo(fifthsIndex: 1, pitchClass: 7, majorLabel: 'G', relativeMinorLabel: 'Em', sharpsOrFlats: 1),
    KeySignatureInfo(fifthsIndex: 2, pitchClass: 2, majorLabel: 'D', relativeMinorLabel: 'Bm', sharpsOrFlats: 2),
    KeySignatureInfo(fifthsIndex: 3, pitchClass: 9, majorLabel: 'A', relativeMinorLabel: 'F#m', sharpsOrFlats: 3),
    KeySignatureInfo(fifthsIndex: 4, pitchClass: 4, majorLabel: 'E', relativeMinorLabel: 'C#m', sharpsOrFlats: 4),
    KeySignatureInfo(
      fifthsIndex: 5,
      pitchClass: 11,
      majorLabel: 'B',
      enharmonicMajorLabel: 'Cb',
      relativeMinorLabel: 'G#m',
      enharmonicMinorLabel: 'Abm',
      sharpsOrFlats: 5,
      enharmonicAccidentals: -7,
    ),
    KeySignatureInfo(
      fifthsIndex: 6,
      pitchClass: 6,
      majorLabel: 'F#',
      enharmonicMajorLabel: 'Gb',
      relativeMinorLabel: 'D#m',
      enharmonicMinorLabel: 'Ebm',
      sharpsOrFlats: 6,
      enharmonicAccidentals: -6,
    ),
    KeySignatureInfo(
      fifthsIndex: 7,
      pitchClass: 1,
      majorLabel: 'C#',
      enharmonicMajorLabel: 'Db',
      relativeMinorLabel: 'A#m',
      enharmonicMinorLabel: 'Bbm',
      sharpsOrFlats: 7,
      enharmonicAccidentals: -5,
    ),
    KeySignatureInfo(fifthsIndex: 8, pitchClass: 8, majorLabel: 'Ab', relativeMinorLabel: 'Fm', sharpsOrFlats: -4),
    KeySignatureInfo(fifthsIndex: 9, pitchClass: 3, majorLabel: 'Eb', relativeMinorLabel: 'Cm', sharpsOrFlats: -3),
    KeySignatureInfo(fifthsIndex: 10, pitchClass: 10, majorLabel: 'Bb', relativeMinorLabel: 'Gm', sharpsOrFlats: -2),
    KeySignatureInfo(fifthsIndex: 11, pitchClass: 5, majorLabel: 'F', relativeMinorLabel: 'Dm', sharpsOrFlats: -1),
  ];

  static const Map<String, List<int>> scaleIntervals = {
    'Mayor (Jónica)': [0, 2, 4, 5, 7, 9, 11],
    'Menor Natural (Eólica)': [0, 2, 3, 5, 7, 8, 10],
    'Menor Armónica (1T½)': [0, 2, 3, 5, 7, 8, 11],
    'Menor Melódica': [0, 2, 3, 5, 7, 9, 11],
    'Dórico': [0, 2, 3, 5, 7, 9, 10],
    'Frigio': [0, 1, 3, 5, 7, 8, 10],
    'Lidio': [0, 2, 4, 6, 7, 9, 11],
    'Mixolidio': [0, 2, 4, 5, 7, 9, 10],
    'Locrio': [0, 1, 3, 5, 6, 8, 10],
    'Lidia b7 (subV7)': [0, 2, 4, 6, 7, 9, 10],
    'Locria #2 (m7b5)': [0, 2, 3, 5, 6, 8, 10],
    'Alterada (Superlocria)': [0, 1, 3, 4, 6, 8, 10],
    'Pentatónica Menor / Blues': [0, 3, 5, 6, 7, 10],
  };

  static const Map<String, List<int>> chordFormulas = {
    'Maj7': [0, 4, 7, 11],
    'm7': [0, 3, 7, 10],
    '7': [0, 4, 7, 10],
    'm7b5': [0, 3, 6, 10],
    'dim7': [0, 3, 6, 9],
    '7sus4': [0, 5, 7, 10],
    'Cuartal': [0, 5, 10, 15],
    'Mayor (Tríada)': [0, 4, 7],
    'Menor (Tríada)': [0, 3, 7],
  };

  static const List<double> _ratios5Limit = [
    1.0, 16 / 15, 9 / 8, 6 / 5, 5 / 4, 4 / 3, 45 / 32, 3 / 2, 8 / 5, 5 / 3, 9 / 5, 15 / 8
  ];
  static const List<double> _ratios7Limit = [
    1.0, 15 / 14, 8 / 7, 7 / 6, 5 / 4, 4 / 3, 7 / 5, 3 / 2, 8 / 5, 5 / 3, 7 / 4, 15 / 8
  ];

  /// Frecuencia exacta en Hz respetando 12-TET, 5-Limit JI o 7-Limit JI respecto a la tónica
  static double midiToFrequency(
    int midiNote, {
    int tonicPitchClass = 0,
    TuningSystem tuning = TuningSystem.tet12,
    double a4Hz = 440.0,
  }) {
    if (tuning == TuningSystem.tet12) {
      return a4Hz * math.pow(2.0, (midiNote - 69) / 12.0).toDouble();
    }
    final tonicMidiBase = 60 + ((tonicPitchClass % 12) + 12) % 12;
    final tonicHz = a4Hz * math.pow(2.0, (tonicMidiBase - 69) / 12.0).toDouble();
    final delta = midiNote - tonicMidiBase;
    final degree = ((delta % 12) + 12) % 12;
    final octaveShift = (delta / 12.0).floor();
    final ratio = tuning == TuningSystem.ji5Limit ? _ratios5Limit[degree] : _ratios7Limit[degree];
    return tonicHz * ratio * math.pow(2.0, octaveShift).toDouble();
  }

  /// Diferencia en cents entre el sistema elegido y 12-TET
  static double centsDifferenceFrom12Tet(int semitoneDegree, TuningSystem tuning) {
    if (tuning == TuningSystem.tet12) return 0.0;
    final d = ((semitoneDegree % 12) + 12) % 12;
    final ratio = tuning == TuningSystem.ji5Limit ? _ratios5Limit[d] : _ratios7Limit[d];
    final jiCents = 1200.0 * (math.log(ratio) / math.ln2);
    return jiCents - (d * 100.0);
  }

  static String noteName(int midi, {bool preferFlats = false, bool includeOctave = true}) {
    final pc = ((midi % 12) + 12) % 12;
    final octave = (midi ~/ 12) - 1;
    final base = preferFlats ? noteNamesFlat[pc] : noteNamesSharp[pc];
    return includeOctave ? '$base$octave' : base;
  }

  static String solfegeSyllable(int midi, int tonicPitchClass) {
    final degree = (((midi - tonicPitchClass) % 12) + 12) % 12;
    return movableDoChromatic[degree];
  }

  static List<int> buildScaleMidi(int rootPitchClass, String scaleName, {int baseOctaveMidi = 60}) {
    final intervals = scaleIntervals[scaleName] ?? scaleIntervals['Mayor (Jónica)']!;
    final rootMidi = baseOctaveMidi + (rootPitchClass % 12);
    return [...intervals.map((i) => rootMidi + i), rootMidi + 12];
  }

  static List<int> buildChordMidi(
    int rootPitchClass,
    String quality, {
    int baseOctaveMidi = 48,
    int inversion = 0,
  }) {
    final formula = chordFormulas[quality] ?? chordFormulas['Maj7']!;
    final rootMidi = baseOctaveMidi + (rootPitchClass % 12);
    final notes = formula.map((i) => rootMidi + i).toList();
    final inv = inversion % notes.length;
    for (int i = 0; i < inv; i++) {
      notes[i] += 12;
    }
    notes.sort();
    return notes;
  }

  /// Acordes cuatríadas diatónicos de una tonalidad mayor con funciones T/S/D y semáforo escala-acorde
  static List<DiatonicChordInfo> diatonicSeventhChords(int rootPitchClass, {bool preferFlats = false}) {
    const majorSteps = [0, 2, 4, 5, 7, 9, 11];
    const qualities = ['Maj7', 'm7', 'm7', 'Maj7', '7', 'm7', 'm7b5'];
    const romans = ['IMaj7', 'IIm7', 'IIIm7', 'IVMaj7', 'V7', 'VIm7', 'VIIm7b5'];
    const funcs = ['T', 'S', 'T', 'S', 'D', 'T', 'D'];
    const scales = ['Jónico', 'Dórico', 'Frigio', 'Lidio', 'Mixolidio', 'Eólico', 'Locrio'];
    const tensions = [
      ['9', '13'],
      ['9', '11', '13'],
      ['11'],
      ['9', '#11', '13'],
      ['9', '13'],
      ['9', '11'],
      ['11', 'b13'],
    ];
    const avoids = [
      ['4 (b9 vs 3ª)'],
      ['Ninguna'],
      ['b9', 'b13'],
      ['Ninguna'],
      ['4 (b9 vs 3ª)'],
      ['b13'],
      ['b9'],
    ];

    final result = <DiatonicChordInfo>[];
    for (int i = 0; i < 7; i++) {
      final pc = (rootPitchClass + majorSteps[i]) % 12;
      final name = preferFlats ? noteNamesFlat[pc] : noteNamesSharp[pc];
      result.add(
        DiatonicChordInfo(
          degree: i + 1,
          roman: romans[i],
          symbol: '$name${qualities[i]}',
          functionTag: funcs[i],
          midiNotes: buildChordMidi(pc, qualities[i], baseOctaveMidi: 48),
          recommendedScale: scales[i],
          availableTensions: tensions[i],
          avoidNotes: avoids[i],
        ),
      );
    }
    return result;
  }

  /// Regla de inversión de intervalos (9 - n)
  static String invertInterval(int number, String quality) {
    final invNumber = 9 - number.clamp(2, 7);
    final invQuality = switch (quality) {
      'Mayor' => 'menor',
      'menor' => 'Mayor',
      'Aumentada' => 'Disminuida',
      'Disminuida' => 'Aumentada',
      _ => 'Justa',
    };
    return '$invNumber.ª $invQuality';
  }

  /// Afinación estándar de guitarra de 1.ª cuerda (E4) a 6.ª cuerda (E2)
  static const List<int> guitarOpenStringsHighToLow = [64, 59, 55, 50, 45, 40];

  /// Rango de trastes aproximado para cada una de las 5 formas móviles CAGED respecto a una tónica
  static (int minFret, int maxFret) cagedFretWindow(int rootPitchClass, String shape) {
    // Raíz en 6ª cuerda (E=4) o 5ª cuerda (A=9)
    final rootOnLowE = ((rootPitchClass - 4) % 12 + 12) % 12;
    final rootOnA = ((rootPitchClass - 9) % 12 + 12) % 12;

    int start = switch (shape) {
      'E' => rootOnLowE,
      'G' => (rootOnLowE - 3 + 12) % 12,
      'A' => rootOnA,
      'C' => (rootOnA - 3 + 12) % 12,
      'D' => (rootOnA + 2) % 12,
      _ => 0,
    };
    if (start > 11) start -= 12;
    return (start, start + 4);
  }

  /// Calculadora de cejilla: devuelve forma recomendada al colocar capo en `capoFret`
  static String capoChordShape(int targetRootPc, int capoFret, {bool preferFlats = false}) {
    final shapePc = ((targetRootPc - capoFret) % 12 + 12) % 12;
    return preferFlats ? noteNamesFlat[shapePc] : noteNamesSharp[shapePc];
  }
}
