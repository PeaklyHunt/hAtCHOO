import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

void main() {
  runApp(const HatchlingRiveApp());
}

class HatchlingRiveApp extends StatelessWidget {
  const HatchlingRiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF111827),
      ),
      home: const HatchlingRiveScreen(),
    );
  }
}

class HatchlingRiveScreen extends StatefulWidget {
  const HatchlingRiveScreen({super.key});

  @override
  State<HatchlingRiveScreen> createState() => _HatchlingRiveScreenState();
}

class _HatchlingRiveScreenState extends State<HatchlingRiveScreen> {
  // Status-Werte
  double _hunger = 80.0; // 0 bis 100
  bool _isHappy = true;

  // Rive State Machine Controller & Inputs
  SMITrigger? _feedTrigger;
  SMIBool? _isHappyInput;
  SMINumber? _hungerInput;
  StateMachineController? _controller;

  void _onRiveInit(Artboard artboard) {
    // Name der State Machine aus Rive Studio (Standard ist oft 'State Machine 1')
    final controller = StateMachineController.fromArtboard(
      artboard,
      'State Machine 1',
    );

    if (controller != null) {
      artboard.addController(controller);
      _controller = controller;

      // Druckt dir alle in der RIV-Datei vorhandenen Inputs in die Konsole:
      for (var input in controller.inputs) {
        print('Name: "${input.name}" | Typ: ${input.runtimeType}');
      }

      // Wir verknüpfen die Rive-Inputs mit unseren Dart-Variablen:
      _feedTrigger = controller.findSMI('feed'); // Trigger für Füttern-Animation
      _isHappyInput = controller.findSMI('isHappy'); // Boolean für Stimmung
      _hungerInput = controller.findSMI('hunger'); // Zahl für Hunger-Level

      // Initalwerte setzen
      _updateRiveInputs();
    }
  }

  void _updateRiveInputs() {
    _isHappyInput?.value = _isHappy;
    _hungerInput?.value = _hunger;
  }

  void _feed() {
    setState(() {
      _hunger = (_hunger + 20).clamp(0.0, 100.0);
      if (_hunger > 40) _isHappy = true;
      _feedTrigger?.fire(); // Löst die Rive-Trigger-Animation aus
      _updateRiveInputs();
    });
  }

  void _starve() {
    setState(() {
      _hunger = (_hunger - 35).clamp(0.0, 100.0);
      if (_hunger < 30) _isHappy = false;
      _updateRiveInputs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rive Hatchling Companion'),
        backgroundColor: const Color(0xFF1F2937),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status Anzeige
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Chip(
                    avatar: const Icon(Icons.restaurant, color: Colors.orange),
                    label: Text('Hunger: ${_hunger.toInt()}%'),
                  ),
                  Chip(
                    avatar: Icon(
                      _isHappy ? Icons.sentiment_very_satisfied : Icons.sentiment_very_dissatisfied,
                      color: _isHappy ? Colors.green : Colors.red,
                    ),
                    label: Text(_isHappy ? 'Glücklich' : 'Traurig'),
                  ),
                ],
              ),
            ),

            // Rive Canvas — Hier wird die Bone-Animation gerendert!
            Expanded(
              child: Center(
                child: RiveAnimation.asset(
                  'assets/rive/hatchling.riv',
                  fit: BoxFit.contain,
                  onInit: _onRiveInit,
                  // Falls die Datei nicht gefunden wird, zeigt Rive einen Fallback
                  placeHolder: const CircularProgressIndicator(),
                ),
              ),
            ),

            // Prompt-Vorschau für das lokale SLM
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: Text(
                'KI-PROMPT: "Du bist der Hatchling. Hunger: ${_hunger.toInt()}%. Stimmung: ${_isHappy ? 'Glücklich' : 'Verärgert'}. Antworte kurz."',
                style: const TextStyle(fontFamily: 'monospace', color: Colors.greenAccent, fontSize: 11),
              ),
            ),

            const SizedBox(height: 16),

            // Interaktionen
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _feed,
                  icon: const Icon(Icons.cake),
                  label: const Text('Füttern'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                ),
                ElevatedButton.icon(
                  onPressed: _starve,
                  icon: const Icon(Icons.fast_forward),
                  label: const Text('Zeit vergehen lassen'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}