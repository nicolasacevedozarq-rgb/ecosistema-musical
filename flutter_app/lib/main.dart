import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'core/state/app_controller.dart';
import 'screens/academy_graph_screen.dart';
import 'screens/adaptive_session_screen.dart';
import 'screens/pro_lab_screen.dart';
import 'screens/reference_hub_screen.dart';
import 'screens/vocal_booth_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EcosistemaMusicalApp());
}

class EcosistemaMusicalApp extends StatelessWidget {
  const EcosistemaMusicalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecosistema Musical — Teoría y Armonía Moderna',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          surface: const Color(0xFFF1F5F9),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      home: const EcosystemShell(),
    );
  }
}

class EcosystemShell extends StatefulWidget {
  const EcosystemShell({super.key});

  @override
  State<EcosystemShell> createState() => _EcosystemShellState();
}

class _EcosystemShellState extends State<EcosystemShell> {
  late final EcosystemController _controller;

  @override
  void initState() {
    super.initState();
    _controller = EcosystemController();
  }

  @override
  void dispose() {
    _controller.audio.stopDrone();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final screens = [
          AcademyGraphScreen(controller: _controller),
          AdaptiveSessionScreen(controller: _controller),
          ReferenceHubScreen(controller: _controller),
          VocalBoothScreen(controller: _controller),
          ProLabScreen(controller: _controller),
        ];

        const destinations = [
          (Icons.hub_rounded, 'Grafo T0–T7'),
          (Icons.hearing_rounded, 'Sesión MLT'),
          (Icons.donut_large_rounded, 'Consulta 4x'),
          (Icons.mic_rounded, 'Cabina Vocal'),
          (Icons.medical_services_rounded, 'Lab Pro'),
        ];

        // Atajos de teclado multiplataforma (Windows / Tablet con teclado físico)
        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.space): () {
              if (_controller.activeTabIndex == 1) {
                _controller.playCurrentQuestionStimulus();
              } else {
                _controller.audio.playMidiNotes(
                  _controller.activeMidiNotes,
                  tonicPitchClass: _controller.activeTonicPitchClass,
                  tuning: _controller.tuningSystem,
                );
              }
            },
            const SingleActivator(LogicalKeyboardKey.keyD): _controller.toggleDrone,
            const SingleActivator(LogicalKeyboardKey.keyK): () => _controller.setTab(0),
            const SingleActivator(LogicalKeyboardKey.keyC): () => _controller.setTab(2),
            const SingleActivator(LogicalKeyboardKey.enter): () {
              if (_controller.activeTabIndex == 1 && _controller.lastFeedback != null) {
                _controller.loadNextAdaptiveQuestion();
              }
            },
            const SingleActivator(LogicalKeyboardKey.escape): () => _controller.audio.stopDrone(),
            const SingleActivator(LogicalKeyboardKey.digit1): () => _answerShortcut(0),
            const SingleActivator(LogicalKeyboardKey.digit2): () => _answerShortcut(1),
            const SingleActivator(LogicalKeyboardKey.digit3): () => _answerShortcut(2),
          },
          child: Focus(
            autofocus: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTabletOrDesktop = constraints.maxWidth >= 760;

                return Scaffold(
                  appBar: AppBar(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F766E),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ecosistema Musical Exponencial',
                                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Teoría Musical, Armonía Moderna y Entrenamiento Instrumental',
                                style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      // Indicador de tonalidad y afinación activa
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Chip(
                          backgroundColor: const Color(0xFF1E293B),
                          side: const BorderSide(color: Color(0xFF334155)),
                          label: Text(
                            '${_controller.activeKeyName} • ${_controller.tuningSystem.code}',
                            style: const TextStyle(color: Color(0xFF5EEAD4), fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Activar/Detener Drone -22 dB (Tecla D)',
                        onPressed: _controller.toggleDrone,
                        icon: Icon(
                          _controller.audio.isDroneActive ? Icons.volume_up_rounded : Icons.volume_mute_rounded,
                          color: _controller.audio.isDroneActive ? const Color(0xFFFBBF24) : Colors.white70,
                        ),
                      ),
                      IconButton(
                        tooltip: _controller.syncStatus,
                        onPressed: _controller.syncWithBackend,
                        icon: const Icon(Icons.sync_rounded, color: Color(0xFF5EEAD4)),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  body: Row(
                    children: [
                      if (isTabletOrDesktop)
                        NavigationRail(
                          backgroundColor: Colors.white,
                          selectedIndex: _controller.activeTabIndex,
                          onDestinationSelected: _controller.setTab,
                          extended: constraints.maxWidth >= 1180,
                          indicatorColor: const Color(0xFFCCFBF1),
                          selectedIconTheme: const IconThemeData(color: Color(0xFF0F766E)),
                          selectedLabelTextStyle: const TextStyle(
                            color: Color(0xFF0F766E),
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                          destinations: destinations
                              .map((d) => NavigationRailDestination(
                                    icon: Icon(d.$1),
                                    label: Text(d.$2),
                                  ))
                              .toList(),
                        ),
                      Expanded(
                        child: IndexedStack(
                          index: _controller.activeTabIndex,
                          children: screens,
                        ),
                      ),
                    ],
                  ),
                  bottomNavigationBar: isTabletOrDesktop
                      ? null
                      : NavigationBar(
                          selectedIndex: _controller.activeTabIndex,
                          onDestinationSelected: _controller.setTab,
                          destinations: destinations
                              .map((d) => NavigationDestination(icon: Icon(d.$1), label: d.$2))
                              .toList(),
                        ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _answerShortcut(int idx) {
    if (_controller.activeTabIndex != 1 || _controller.lastFeedback != null) return;
    final q = _controller.currentQuestion;
    if (q != null && idx < q.answers.length) {
      _controller.submitAnswer(q.answers[idx]);
    }
  }
}
