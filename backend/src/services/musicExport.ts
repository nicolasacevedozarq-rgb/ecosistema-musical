/**
 * Exportador estándar MusicXML 4.0 y Standard MIDI File (SMF Type 0)
 * Habilita partituras editables y exportación directa a DAW desde la Fase 1–3.
 */

export interface ExportNoteEvent {
  midi: number;
  startBeat: number;
  durationBeats: number;
  velocity?: number;
  chordSymbol?: string;
}

const NOTE_NAMES_SHARP = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];

function midiToStepAlterOctave(midi: number): { step: string; alter: number; octave: number } {
  const pc = ((midi % 12) + 12) % 12;
  const octave = Math.floor(midi / 12) - 1;
  const name = NOTE_NAMES_SHARP[pc];
  return {
    step: name[0],
    alter: name.includes('#') ? 1 : 0,
    octave,
  };
}

export function generateMusicXml(
  title: string,
  bpm: number,
  fifths: number,
  events: ExportNoteEvent[]
): string {
  const divisions = 4; // 16th note resolution
  const sorted = [...events].sort((a, b) => a.startBeat - b.startBeat);
  const measureXml = sorted
    .map((ev) => {
      const { step, alter, octave } = midiToStepAlterOctave(ev.midi);
      const duration = Math.max(1, Math.round(ev.durationBeats * divisions));
      const type =
        ev.durationBeats >= 4
          ? 'whole'
          : ev.durationBeats >= 2
          ? 'half'
          : ev.durationBeats >= 1
          ? 'quarter'
          : 'eighth';
      return `      <note>
        <pitch>
          <step>${step}</step>
          ${alter !== 0 ? `<alter>${alter}</alter>` : ''}
          <octave>${octave}</octave>
        </pitch>
        <duration>${duration}</duration>
        <type>${type}</type>
      </note>`;
    })
    .join('\n');

  const safeTitle = title.replace(/[<>&"]/g, '');

  return `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE score-partwise PUBLIC "-//Recordare//DTD MusicXML 4.0 Partwise//EN" "http://www.musicxml.org/dtds/partwise.dtd">
<score-partwise version="4.0">
  <work>
    <work-title>${safeTitle}</work-title>
  </work>
  <part-list>
    <score-part id="P1">
      <part-name>Ecosistema Musical</part-name>
    </score-part>
  </part-list>
  <part id="P1">
    <measure number="1">
      <attributes>
        <divisions>${divisions}</divisions>
        <key><fifths>${fifths}</fifths></key>
        <time><beats>4</beats><beat-type>4</beat-type></time>
        <clef><sign>G</sign><line>2</line></clef>
      </attributes>
      <direction placement="above">
        <sound tempo="${bpm}"/>
      </direction>
${measureXml}
    </measure>
  </part>
</score-partwise>`;
}

function writeVarLen(value: number): number[] {
  let buffer = value & 0x7f;
  const bytes: number[] = [];
  let v = value >> 7;
  while (v > 0) {
    buffer <<= 8;
    buffer |= (v & 0x7f) | 0x80;
    v >>= 7;
  }
  while (true) {
    bytes.push(buffer & 0xff);
    if (buffer & 0x80) {
      buffer >>= 8;
    } else {
      break;
    }
  }
  return bytes;
}

export function generateMidiBuffer(bpm: number, events: ExportNoteEvent[]): Buffer {
  const ticksPerQuarter = 480;
  const microsecondsPerBeat = Math.round(60_000_000 / Math.max(30, Math.min(300, bpm)));

  interface RawTrackEvent {
    tick: number;
    bytes: number[];
  }

  const raw: RawTrackEvent[] = [
    {
      tick: 0,
      bytes: [
        0xff,
        0x51,
        0x03,
        (microsecondsPerBeat >> 16) & 0xff,
        (microsecondsPerBeat >> 8) & 0xff,
        microsecondsPerBeat & 0xff,
      ],
    },
  ];

  for (const ev of events) {
    const startTick = Math.max(0, Math.round(ev.startBeat * ticksPerQuarter));
    const endTick = Math.max(startTick + 30, Math.round((ev.startBeat + ev.durationBeats) * ticksPerQuarter));
    const vel = Math.max(1, Math.min(127, ev.velocity ?? 96));
    const note = Math.max(0, Math.min(127, ev.midi));
    raw.push({ tick: startTick, bytes: [0x90, note, vel] });
    raw.push({ tick: endTick, bytes: [0x80, note, 0x00] });
  }

  raw.sort((a, b) => a.tick - b.tick);

  const trackData: number[] = [];
  let lastTick = 0;
  for (const ev of raw) {
    const delta = Math.max(0, ev.tick - lastTick);
    lastTick = ev.tick;
    trackData.push(...writeVarLen(delta), ...ev.bytes);
  }
  // End of track
  trackData.push(0x00, 0xff, 0x2f, 0x00);

  const header = Buffer.from([
    0x4d, 0x54, 0x68, 0x64, // MThd
    0x00, 0x00, 0x00, 0x06, // header length
    0x00, 0x00, // Format 0
    0x00, 0x01, // 1 track
    (ticksPerQuarter >> 8) & 0xff,
    ticksPerQuarter & 0xff,
  ]);

  const trackLen = trackData.length;
  const trackHeader = Buffer.from([
    0x4d, 0x54, 0x72, 0x6b, // MTrk
    (trackLen >> 24) & 0xff,
    (trackLen >> 16) & 0xff,
    (trackLen >> 8) & 0xff,
    trackLen & 0xff,
  ]);

  return Buffer.concat([header, trackHeader, Buffer.from(trackData)]);
}
