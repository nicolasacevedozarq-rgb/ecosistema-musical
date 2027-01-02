import 'dart:convert';
import 'dart:typed_data';
import 'music_theory.dart';

class ScoreNoteEvent {
  final int midi;
  final double startBeat;
  final double durationBeats;
  final int velocity;

  const ScoreNoteEvent({
    required this.midi,
    required this.startBeat,
    required this.durationBeats,
    this.velocity = 96,
  });
}

/// Generador local offline-first de MusicXML 4.0 y Standard MIDI File (.mid)
class MusicXmlMidiExporter {
  static String generateMusicXml({
    required String title,
    required int bpm,
    required int fifths,
    required List<ScoreNoteEvent> events,
  }) {
    const divisions = 4;
    final sorted = [...events]..sort((a, b) => a.startBeat.compareTo(b.startBeat));
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln(
        '<!DOCTYPE score-partwise PUBLIC "-//Recordare//DTD MusicXML 4.0 Partwise//EN" "http://www.musicxml.org/dtds/partwise.dtd">');
    buffer.writeln('<score-partwise version="4.0">');
    buffer.writeln('  <work><work-title>${_escapeXml(title)}</work-title></work>');
    buffer.writeln('  <part-list><score-part id="P1"><part-name>Ecosistema Musical</part-name></score-part></part-list>');
    buffer.writeln('  <part id="P1">');
    buffer.writeln('    <measure number="1">');
    buffer.writeln('      <attributes>');
    buffer.writeln('        <divisions>$divisions</divisions>');
    buffer.writeln('        <key><fifths>$fifths</fifths></key>');
    buffer.writeln('        <time><beats>4</beats><beat-type>4</beat-type></time>');
    buffer.writeln('        <clef><sign>G</sign><line>2</line></clef>');
    buffer.writeln('      </attributes>');
    buffer.writeln('      <direction placement="above"><sound tempo="$bpm"/></direction>');

    for (final ev in sorted) {
      final pc = ((ev.midi % 12) + 12) % 12;
      final octave = (ev.midi ~/ 12) - 1;
      final sharpName = MusicTheory.noteNamesSharp[pc];
      final step = sharpName[0];
      final alter = sharpName.contains('#') ? 1 : 0;
      final duration = (ev.durationBeats * divisions).round().clamp(1, 32);
      final type = ev.durationBeats >= 4
          ? 'whole'
          : ev.durationBeats >= 2
              ? 'half'
              : ev.durationBeats >= 1
                  ? 'quarter'
                  : 'eighth';
      buffer.writeln('      <note>');
      buffer.writeln('        <pitch>');
      buffer.writeln('          <step>$step</step>');
      if (alter != 0) buffer.writeln('          <alter>$alter</alter>');
      buffer.writeln('          <octave>$octave</octave>');
      buffer.writeln('        </pitch>');
      buffer.writeln('        <duration>$duration</duration>');
      buffer.writeln('        <type>$type</type>');
      buffer.writeln('      </note>');
    }

    buffer.writeln('    </measure>');
    buffer.writeln('  </part>');
    buffer.writeln('</score-partwise>');
    return buffer.toString();
  }

  static Uint8List generateMidiBytes({
    required int bpm,
    required List<ScoreNoteEvent> events,
  }) {
    const tpq = 480;
    final usPerBeat = (60000000 / bpm.clamp(30, 280)).round();
    final raw = <(int tick, List<int> bytes)>[
      (
        0,
        [
          0xFF,
          0x51,
          0x03,
          (usPerBeat >> 16) & 0xFF,
          (usPerBeat >> 8) & 0xFF,
          usPerBeat & 0xFF,
        ]
      ),
    ];

    for (final ev in events) {
      final startTick = (ev.startBeat * tpq).round().clamp(0, 1 << 24);
      final endTick = ((ev.startBeat + ev.durationBeats) * tpq).round().clamp(startTick + 30, 1 << 24);
      final note = ev.midi.clamp(0, 127);
      final vel = ev.velocity.clamp(1, 127);
      raw.add((startTick, [0x90, note, vel]));
      raw.add((endTick, [0x80, note, 0x00]));
    }
    raw.sort((a, b) => a.$1.compareTo(b.$1));

    final trackData = <int>[];
    var lastTick = 0;
    for (final item in raw) {
      final delta = (item.$1 - lastTick).clamp(0, 1 << 24);
      lastTick = item.$1;
      trackData.addAll(_varLen(delta));
      trackData.addAll(item.$2);
    }
    trackData.addAll([0x00, 0xFF, 0x2F, 0x00]);

    final out = BytesBuilder();
    out.add([0x4D, 0x54, 0x68, 0x64, 0x00, 0x00, 0x00, 0x06, 0x00, 0x00, 0x00, 0x01, (tpq >> 8) & 0xFF, tpq & 0xFF]);
    final len = trackData.length;
    out.add([
      0x4D,
      0x54,
      0x72,
      0x6B,
      (len >> 24) & 0xFF,
      (len >> 16) & 0xFF,
      (len >> 8) & 0xFF,
      len & 0xFF,
    ]);
    out.add(trackData);
    return out.toBytes();
  }

  static String toBase64Utf8(String text) => base64Encode(utf8.encode(text));
  static String toBase64Bytes(Uint8List bytes) => base64Encode(bytes);

  static List<int> _varLen(int value) {
    var buffer = value & 0x7F;
    var v = value >> 7;
    while (v > 0) {
      buffer <<= 8;
      buffer |= (v & 0x7F) | 0x80;
      v >>= 7;
    }
    final res = <int>[];
    while (true) {
      res.add(buffer & 0xFF);
      if ((buffer & 0x80) != 0) {
        buffer >>= 8;
      } else {
        break;
      }
    }
    return res;
  }

  static String _escapeXml(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
}
