import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/voice_service.dart';

class PTTButton extends StatefulWidget {
  final Function(bool isTalking)? onChanged;
  const PTTButton({super.key, this.onChanged});

  @override
  State<PTTButton> createState() => _PTTButtonState();
}

class _PTTButtonState extends State<PTTButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _updateTalking(bool talking) {
    if (_isPressed == talking) return;
    setState(() {
      _isPressed = talking;
    });

    if (talking) {
      _pulseController.forward();
      HapticFeedback.lightImpact();
      HapticFeedback.vibrate();
    } else {
      _pulseController.reverse();
      HapticFeedback.selectionClick();
    }

    voiceService.setMicActive(talking);
    if (widget.onChanged != null) {
      widget.onChanged!(talking);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (event) {
        if (event.logicalKey == LogicalKeyboardKey.space) {
          _updateTalking(event is KeyDownEvent);
        }
      },
      child: GestureDetector(
        onLongPressStart: (_) => _updateTalking(true),
        onLongPressEnd: (_) => _updateTalking(false),
        onTapDown: (_) => _updateTalking(true),
        onTapUp: (_) => _updateTalking(false),
        onTapCancel: () => _updateTalking(false),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: _isPressed ? const Color(0xFFE11D48) : const Color(0xFF210C35).withOpacity(0.9),
              shape: BoxShape.circle,
              border: Border.all(
                color: _isPressed ? const Color(0xFFFFB800) : const Color(0xFF8B5CF6).withOpacity(0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _isPressed ? const Color(0xFFE11D48).withOpacity(0.4) : const Color(0xFF8B5CF6).withOpacity(0.12),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                _isPressed ? Icons.mic : Icons.mic_none_rounded,
                color: _isPressed ? Colors.white : const Color(0xFFFFB800),
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}