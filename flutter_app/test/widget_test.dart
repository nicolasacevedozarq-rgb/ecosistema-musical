import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecosistema_musical/core/music/music_theory.dart';
import 'package:ecosistema_musical/core/music/musicxml_midi.dart';
import 'package:ecosistema_musical/core/state/app_controller.dart';
import 'package:ecosistema_musical/main.dart';

void main() {
  test('MusicTheory calculates 5-Limit and 7-Limit JI deviations accurately', () {
    final m3Cents5JI = MusicTheory.centsDifferenceFrom12Tet(4, TuningSystem.ji5Limit);
    expect(m3Cents5JI, closeTo(-13.69, 0.2));

    final m7Cents7JI = MusicTheory.centsDifferenceFrom12Tet(10, TuningSystem.ji7Limit);
    expect(m7Cents7JI, closeTo(-31.17, 0.2));

    expect(MusicTheory.invertInterval(3, 'Mayor'), '6.ª menor');
    expect(MusicTheory.invertInterval(5, 'Justa'), '4.ª Justa');
  });

  test('MusicXmlMidiExporter generates valid MusicXML 4.0 and SMF MIDI bytes', () {
    const events = [
      ScoreNoteEvent(midi: 60, startBeat: 0, durationBeats: 1),
      ScoreNoteEvent(midi: 64, startBeat: 1, durationBeats: 1),
    ];
    final xml = MusicXmlMidiExporter.generateMusicXml(title: 'Test', bpm: 108, fifths: 0, events: events);
    expect(xml.contains('<score-partwise version="4.0">'), isTrue);

    final midi = MusicXmlMidiExporter.generateMidiBytes(bpm: 108, events: events);
    expect(String.fromCharCodes(midi.sublist(0, 4)), 'MThd');
  });

  test('Vocal diagnostic classifies flat, sharp, scooping, drift, and octave equivalence', () {
    final ctrl = EcosystemController();
    expect(ctrl.diagnoseVocalDeviation(avgCents: -38, startCents: -35, endCents: -40, isOctaveEquivalent: false).code, 'flat');
    expect(ctrl.diagnoseVocalDeviation(avgCents: 36, startCents: 32, endCents: 40, isOctaveEquivalent: false).code, 'sharp');
    expect(ctrl.diagnoseVocalDeviation(avgCents: -15, startCents: -48, endCents: -4, isOctaveEquivalent: false).code, 'scooping');
    expect(ctrl.diagnoseVocalDeviation(avgCents: -18, startCents: -5, endCents: -40, isOctaveEquivalent: false).code, 'drift');
    expect(ctrl.diagnoseVocalDeviation(avgCents: -8, startCents: -8, endCents: -8, isOctaveEquivalent: true).isPass, isTrue);
  });

  testWidgets('EcosistemaMusicalApp renders cleanly on tablet viewport (1280x800)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const EcosistemaMusicalApp());
    await tester.pumpAndSettle();

    expect(find.text('Ecosistema Musical Exponencial'), findsOneWidget);
    expect(find.text('Grafo T0–T7'), findsOneWidget);
    expect(find.text('Consulta 4x'), findsOneWidget);

    // Navegar a Consulta 4x (Círculo de Quintas, Pentagrama, Teclado, Mástil CAGED)
    await tester.tap(find.text('Consulta 4x'));
    await tester.pumpAndSettle();
    expect(find.text('Círculo de Quintas Interactivo'), findsOneWidget);

    // Navegar a Lab Pro (Cirugía Armónica + Piano Roll)
    await tester.tap(find.text('Lab Pro'));
    await tester.pumpAndSettle();
    expect(find.text('Cirugía Armónica en 4 Pasos y Semáforo Escala–Acorde'), findsOneWidget);
  });
}
