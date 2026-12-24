import '../models/checklist_item.dart';

/// Computes overall and weighted office evacuation readiness (0.0 to 1.0).
class ReadinessCalculator {
  const ReadinessCalculator._();

  static double scoreChecklist(List<ChecklistItem> items) {
    if (items.isEmpty) {
      return 0;
    }
    final completed = items.where((item) => item.isCompleted).length;
    return completed / items.length;
  }

  static double weightedScoreChecklist(List<ChecklistItem> items) {
    if (items.isEmpty) {
      return 0;
    }
    var totalWeight = 0;
    var completedWeight = 0;
    for (final item in items) {
      totalWeight += item.priority.weight;
      if (item.isCompleted) {
        completedWeight += item.priority.weight;
      }
    }
    if (totalWeight == 0) {
      return 0;
    }
    return completedWeight / totalWeight;
  }
}
