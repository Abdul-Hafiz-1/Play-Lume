import 'package:flutter/material.dart';
import 'lume_ribbon_transition.dart';
import 'lume_welcome_overlay.dart';
import 'lume_crystal_transition.dart';
import '../../core/theme/lume_colors.dart';

enum LumeTransitionState { idle, preparing, inProgress, completing }
enum LumeTransitionType { ribbon, welcome, crystal, none }

class LumeTransitionConfig {
  final LumeTransitionType type;
  final RibbonDirection? direction;
  final RibbonPreset? preset;
  final List<Color>? colors;
  final Duration? duration;
  final int? ribbonCount;
  final String? name;
  final List<String>? greetings;
  final Color? glowColor;
  final VoidCallback? onComplete;

  const LumeTransitionConfig({
    this.type = LumeTransitionType.none,
    this.direction,
    this.preset,
    this.colors,
    this.duration,
    this.ribbonCount,
    this.name,
    this.greetings,
    this.glowColor,
    this.onComplete,
  });
}

class LumePageTransitionController extends ChangeNotifier {
  LumeTransitionState _state = LumeTransitionState.idle;
  LumeTransitionType _activeType = LumeTransitionType.none;
  LumeTransitionConfig _activeConfig = const LumeTransitionConfig();

  LumeTransitionState get state => _state;
  LumeTransitionType get activeType => _activeType;
  LumeTransitionConfig get activeConfig => _activeConfig;

  void startTransition(LumeTransitionType type, [LumeTransitionConfig? config]) {
    _activeType = type;
    _activeConfig = config ?? LumeTransitionConfig(type: type);
    _state = LumeTransitionState.preparing;
    notifyListeners();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _state = LumeTransitionState.inProgress;
      notifyListeners();
    });
  }

  void finishTransition() {
    _state = LumeTransitionState.completing;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 200), () {
      _state = LumeTransitionState.idle;
      _activeType = LumeTransitionType.none;
      if (_activeConfig.onComplete != null) {
        _activeConfig.onComplete!();
      }
      notifyListeners();
    });
  }
}

class LumePageTransitionProvider extends InheritedNotifier<LumePageTransitionController> {
  const LumePageTransitionProvider({
    Key? key,
    required LumePageTransitionController controller,
    required Widget child,
  }) : super(key: key, notifier: controller, child: child);

  static LumePageTransitionController of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<LumePageTransitionProvider>();
    assert(provider != null, 'No LumePageTransitionProvider found in context');
    return provider!.notifier!;
  }
}

class LumeTransitionOverlayWrapper extends StatelessWidget {
  final LumePageTransitionController controller;
  final Widget child;

  const LumeTransitionOverlayWrapper({
    Key? key,
    required this.controller,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final type = controller.activeType;
    final config = controller.activeConfig;

    final isActive = state == LumeTransitionState.inProgress ||
        state == LumeTransitionState.preparing;

    return Stack(
      children: [
        child,

        if (type == LumeTransitionType.ribbon)
          LumeRibbonTransition(
            isActive: isActive,
            direction: config.direction ?? RibbonDirection.leftToRight,
            preset: config.preset ?? RibbonPreset.defaultValue,
            colors: config.colors,
            duration: config.duration ?? const Duration(milliseconds: 650),
            ribbonCount: config.ribbonCount ?? 6,
            onComplete: controller.finishTransition,
          ),

        if (type == LumeTransitionType.welcome)
          LumeWelcomeOverlay(
            visible: isActive,
            name: config.name ?? 'Player',
            greetings: config.greetings,
            duration: config.duration ?? const Duration(milliseconds: 2200),
            onComplete: controller.finishTransition,
          ),

        if (type == LumeTransitionType.crystal)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: LumeCrystalTransition(
                  isActive: isActive,
                  glowColor: config.glowColor ?? LumeColors.lavender,
                  duration: config.duration ?? const Duration(milliseconds: 1200),
                  onComplete: controller.finishTransition,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
