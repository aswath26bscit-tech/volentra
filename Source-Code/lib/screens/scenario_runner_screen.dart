import 'package:flutter/material.dart';

class ScenarioRunnerScreen extends StatelessWidget {
  const ScenarioRunnerScreen({super.key, required this.scenarioId});

  final String scenarioId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scenario')),
      body: Center(
        child: Text('Scenario $scenarioId (implemented in M5)'),
      ),
    );
  }
}
