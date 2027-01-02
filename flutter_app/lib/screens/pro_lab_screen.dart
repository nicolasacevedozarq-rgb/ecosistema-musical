import 'package:material_ui/material_ui.dart';
import '../core/curriculum/curriculum_data.dart';
import '../core/curriculum/curriculum_models.dart';
import '../core/music/musicxml_midi.dart';
import '../core/state/app_controller.dart';
import '../visualizers/piano_roll_widget.dart';

/// Laboratorio Pro, Cirugía Armónica en 4 Pasos, Semáforo Escala–Acorde,
/// Piano Roll, Exportación MIDI/MusicXML y Atajos Windows (Arquitectura Fase 3)
class ProLabScreen extends StatefulWidget {
  final EcosystemController controller;
  const ProLabScreen({super.key, required this.controller});

  @override
  State<ProLabScreen> createState() => _ProLabScreenState();
}

class _ProLabScreenState extends State<ProLabScreen> {
  int _selectedSheetIdx = 0;
  int _selectedBarIdx = 0;
  bool _reharmonizedTritoneView = true;

  Future<void> _exportMusicXml(List<ScoreNoteEvent> events) async {
    final c = widget.controller;
    final xml = MusicXmlMidiExporter.generateMusicXml(
      title: 'Ecosistema Musical (${c.activeKeyName})',
      bpm: 112,
      fifths: c.activeKey.displayAccidentals(c.preferFlats),
      events: events,
    );
    final downloaded = await c.audio.downloadFile(
      'ecosistema_arreglo.musicxml',
      'application/vnd.recordare.musicxml+xml',
      MusicXmlMidiExporter.toBase64Utf8(xml),
    );
    if (!mounted) return;
    if (downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('MusicXML 4.0 descargado (ecosistema_arreglo.musicxml)')),
      );
    } else {
      _showExportPreviewDialog('MusicXML 4.0 generado (${xml.length} bytes)', xml);
    }
  }

  Future<void> _exportMidi(List<ScoreNoteEvent> events) async {
    final c = widget.controller;
    final bytes = MusicXmlMidiExporter.generateMidiBytes(bpm: 112, events: events);
    final downloaded = await c.audio.downloadFile(
      'ecosistema_arreglo.mid',
      'audio/midi',
      MusicXmlMidiExporter.toBase64Bytes(bytes),
    );
    if (!mounted) return;
    if (downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Archivo MIDI estándar (.mid) descargado (${bytes.length} bytes)')),
      );
    } else {
      _showExportPreviewDialog(
        'Standard MIDI File generado (${bytes.length} bytes)',
        'Encabezado SMF válido (MThd + MTrk) listo para exportar a tu DAW.\nEventos exportados: ${events.length} notas.',
      );
    }
  }

  void _showExportPreviewDialog(String title, String body) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: SelectableText(body, style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5)),
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar')),
        ],
      ),
    );
  }

  Future<void> _playFullProgression(RepertoireLeadSheet sheet) async {
    final c = widget.controller;
    for (int i = 0; i < sheet.bars.length; i++) {
      setState(() => _selectedBarIdx = i);
      final bar = sheet.bars[i];
      c.setCustomActiveNotes(bar.midiVoicing, '${bar.symbol} (${bar.roman})', playAudio: true);
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final sheet = CurriculumData.leadSheets[_selectedSheetIdx];
    final bar = sheet.bars[_selectedBarIdx.clamp(0, sheet.bars.length - 1)];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cirugía Armónica en 4 Pasos sobre Referentes Reales
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(Icons.medical_services_rounded, color: Color(0xFF059669)),
                      const Text(
                        'Cirugía Armónica en 4 Pasos y Semáforo Escala–Acorde',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      ),
                      FilledButton.icon(
                        onPressed: () => _playFullProgression(sheet),
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Tocar Combo Virtual'),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                // Selector de referente real
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(CurriculumData.leadSheets.length, (i) {
                    final ls = CurriculumData.leadSheets[i];
                    final selected = i == _selectedSheetIdx;
                    return ChoiceChip(
                      selected: selected,
                      label: Text('${ls.genre}: ${ls.title}'),
                      selectedColor: const Color(0xFF0F766E),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : const Color(0xFF0F172A),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected: (_) => setState(() {
                        _selectedSheetIdx = i;
                        _selectedBarIdx = 0;
                      }),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Text(
                  'Referente idiomático (Yeites / Reefs / Patterns): ${sheet.styleElementNote}',
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569), fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 14),
                // Compases con Flechas Enteras (5ª justa) y Punteadas (Sustituto Tritonal)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(sheet.bars.length, (i) {
                      final b = sheet.bars[i];
                      final selected = i == _selectedBarIdx;
                      return Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() => _selectedBarIdx = i);
                              c.setCustomActiveNotes(
                                b.midiVoicing,
                                '${b.symbol} (${b.roman}) • ${b.scaleGreen}',
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 140),
                              width: 175,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: selected ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected ? const Color(0xFF14B8A6) : const Color(0xFFCBD5E1),
                                  width: selected ? 2.2 : 1.2,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        b.roman,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11.5,
                                          color: selected ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: selected ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          b.functionTag,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: selected ? Colors.white : const Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    b.symbol,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: selected ? Colors.white : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    b.scaleGreen,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected ? const Color(0xFF34D399) : const Color(0xFF059669),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (i < sheet.bars.length - 1) _arrowConnector(b.arrowToNext),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),
                // Semáforo Escala–Acorde del compás seleccionado
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _trafficBadge('VERDE • Escala Exacta', bar.scaleGreen, const Color(0xFF16A34A)),
                      _trafficBadge('VERDE • Tensiones Disponibles', bar.tensionsGreen.join(', '), const Color(0xFF0F766E)),
                      _trafficBadge('ROJO • Notas a Evitar', bar.avoidRed.join(', '), const Color(0xFFDC2626)),
                      Text(
                        'Paso 4 (Cirugía): ${bar.analysisNoteEs}',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Mesa comparativa de rearmonización: mostrar sustitución tritonal (flechas punteadas)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  value: _reharmonizedTritoneView,
                  onChanged: (v) => setState(() => _reharmonizedTritoneView = v),
                ),
              ],
            ),
            ),
          ),
          const SizedBox(height: 18),
          // Piano Roll Interactivo + Exportación MIDI / MusicXML
          PianoRollWidget(
            audio: c.audio,
            tonicPitchClass: c.activeTonicPitchClass,
            tuning: c.tuningSystem,
            bpm: sheet.bpm,
            onExportMusicXml: _exportMusicXml,
            onExportMidi: _exportMidi,
          ),
          const SizedBox(height: 16),
          // Paridad Windows: Atajos de teclado activos
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Wrap(
              spacing: 14,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.keyboard_rounded, color: Color(0xFF0F172A), size: 18),
                Text('Atajos de Teclado (Windows / Tablet con teclado):',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
                Chip(label: Text('SPACE: Escuchar Estímulo', style: TextStyle(fontSize: 11))),
                Chip(label: Text('D: Drone -22 dB', style: TextStyle(fontSize: 11))),
                Chip(label: Text('C: Círculo de Quintas', style: TextStyle(fontSize: 11))),
                Chip(label: Text('K: Academia / Grafo', style: TextStyle(fontSize: 11))),
                Chip(label: Text('1–3: Responder • ENTER: Siguiente', style: TextStyle(fontSize: 11))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrowConnector(String type) {
    final (label, color, icon) = switch (type) {
      'solid_p5' => ('5ª J (entera)', const Color(0xFF0F766E), Icons.arrow_forward_rounded),
      'dashed_tritone' => ('subV7 (punteada)', const Color(0xFFD97706), Icons.trending_flat_rounded),
      'bracket_ii' => ('IIm7 rel.', const Color(0xFF0284C7), Icons.linear_scale_rounded),
      _ => ('→', const Color(0xFF94A3B8), Icons.chevron_right_rounded),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _trafficBadge(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: color)),
          Text(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
        ],
      ),
    );
  }
}
