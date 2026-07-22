import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/lume_transition_timeline.dart';

class LumeTransitionSequenceState {
  final int currentStepIndex;
  final LumeTimelineStep? currentStep;
  final bool isSequencing;
  final bool isCancelled;

  const LumeTransitionSequenceState({
    required this.currentStepIndex,
    required this.currentStep,
    required this.isSequencing,
    required this.isCancelled,
  });
}

class LumeTransitionSequenceRunner extends ChangeNotifier {
  LumeTransitionSequenceState _state = const LumeTransitionSequenceState(
    currentStepIndex: -1,
    currentStep: null,
    isSequencing: false,
    isCancelled: false,
  );

  bool _isCancelled = false;
  LumeTransitionSequenceState get state => _state;

  void cancel() {
    _isCancelled = true;
    _state = const LumeTransitionSequenceState(
      currentStepIndex: -1,
      currentStep: null,
      isSequencing: false,
      isCancelled: true,
    );
    notifyListeners();
  }

  Future<void> runSequence(List<LumeTimelineStep> steps) async {
    _isCancelled = false;

    _state = LumeTransitionSequenceState(
      currentStepIndex: 0,
      currentStep: steps.isNotEmpty ? steps[0] : null,
      isSequencing: true,
      isCancelled: false,
    );
    notifyListeners();

    for (int i = 0; i < steps.length; i++) {
      if (_isCancelled) break;

      final step = steps[i];
      _state = LumeTransitionSequenceState(
        currentStepIndex: i,
        currentStep: step,
        isSequencing: true,
        isCancelled: false,
      );
      notifyListeners();

      await Future.delayed(step.duration);

      if (_isCancelled) break;
    }

    if (!_isCancelled) {
      _state = LumeTransitionSequenceState(
        currentStepIndex: steps.length,
        currentStep: null,
        isSequencing: false,
        isCancelled: false,
      );
      notifyListeners();
    }
  }

  Future<void> playPreset(LumeTimelinePresetName presetName, [String? playerName]) async {
    final preset = LumeTransitionTimeline.presets[presetName];
    if (preset == null) return;

    final steps = preset.steps.map((s) {
      if (playerName != null && s.greetings != null) {
        return LumeTimelineStep(
          name: s.name,
          action: s.action,
          duration: s.duration,
          direction: s.direction,
          preset: s.preset,
          colors: s.colors,
          playerName: playerName,
          greetings: s.greetings,
          gradientPalette: s.gradientPalette,
        );
      }
      return s;
    }).toList();

    await runSequence(steps);
  }
}
