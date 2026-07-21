import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/voice_service.dart';
import '../screens/comms/comm_room_screen.dart';

class FloatingPTTHub extends StatefulWidget {
  final Offset initialPosition;
  final VoidCallback onDispose;

  const FloatingPTTHub({
    super.key,
    required this.initialPosition,
    required this.onDispose,
  });

  @override
  State<FloatingPTTHub> createState() => _FloatingPTTHubState();
}

class _FloatingPTTHubState extends State<FloatingPTTHub> with SingleTickerProviderStateMixin {
  late Offset pos;
  bool _isExpanded = false;
  bool _isLocked = false;
  Timer? _inactivityTimer;

  // Real-time Speaker Notification Toast
  String? _speakerNotificationText;
  Timer? _notificationDismissTimer;
  StreamSubscription? _speakerSubscription;

  // Pulse wave animation for active transmission
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    pos = widget.initialPosition;
    _startInactivityTimer();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Listen to real-time speaker notifications
    _speakerSubscription = voiceService.speakerNotifications.stream.listen((event) {
      if (!_isExpanded && mounted) {
        setState(() {
          _speakerNotificationText = event;
        });
        _notificationDismissTimer?.cancel();
        _notificationDismissTimer = Timer(const Duration(milliseconds: 2500), () {
          if (mounted) {
            setState(() {
              _speakerNotificationText = null;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    _notificationDismissTimer?.cancel();
    _speakerSubscription?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _isExpanded) {
        setState(() {
          _isExpanded = false;
        });
        HapticFeedback.lightImpact();
      }
    });
  }

  void _resetInactivityTimer() {
    if (_isExpanded) {
      _startInactivityTimer();
    }
  }

  void _openDashboard(BuildContext context) {
    final currentRoom = voiceService.currentChannel.value;
    if (currentRoom != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CommRoomScreen(roomCode: currentRoom),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _resetInactivityTimer,
        child: Draggable(
          feedback: _buildHubWidget(true),
          childWhenDragging: const SizedBox.shrink(),
          onDragEnd: (details) {
            // Snaps to closest horizontal screen edge and bounds checks viewport boundaries
            double targetX = details.offset.dx;
            double targetY = details.offset.dy;

            if (targetX < size.width / 2) {
              targetX = 16.0;
            } else {
              targetX = size.width - 80.0;
            }

            // Bound checks Y coordinates to prevent status bar overlap
            if (targetY < 60.0) targetY = 60.0;
            if (targetY > size.height - 130.0) targetY = size.height - 130.0;

            setState(() {
              pos = Offset(targetX, targetY);
            });
            _resetInactivityTimer();
          },
          child: _buildHubWidget(false),
        ),
      ),
    );
  }

  Widget _buildHubWidget(bool isDragging) {
    return Material(
      color: Colors.transparent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onDoubleTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
              HapticFeedback.mediumImpact();
              if (_isExpanded) {
                _startInactivityTimer();
              }
            },
            onVerticalDragEnd: (details) {
              if (details.primaryVelocity == null) return;
              if (details.primaryVelocity! < -300) {
                // Swipe Upward: Lock Transmission On
                voiceService.setMicActive(true);
                setState(() {
                  _isLocked = true;
                });
                HapticFeedback.heavyImpact();
              } else if (details.primaryVelocity! > 300) {
                // Swipe Downward: Cancel/Release Transmission
                voiceService.setMicActive(false);
                setState(() {
                  _isLocked = false;
                });
                HapticFeedback.selectionClick();
              }
            },
            onLongPressStart: (_) {
              if (!_isLocked) {
                HapticFeedback.mediumImpact();
                voiceService.setMicActive(true);
              }
            },
            onLongPressEnd: (_) {
              if (!_isLocked) {
                voiceService.setMicActive(false);
              }
            },
            child: ValueListenableBuilder<bool>(
              valueListenable: voiceService.localMuted,
              builder: (context, localMuted, _) {
                final isTransmitting = !localMuted;

                return AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: isTransmitting ? _pulseAnimation.value : 1.0,
                      child: child,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isTransmitting 
                          ? const Color(0xFF00CED1) 
                          : (localMuted ? const Color(0xFFE11D48) : const Color(0xFF210C35).withOpacity(0.92)),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _isLocked ? const Color(0xFFFFB800) : Colors.white.withOpacity(0.3),
                        width: 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isTransmitting ? const Color(0xFF00CED1) : const Color(0xFF8B5CF6)).withOpacity(0.35),
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        isTransmitting ? Icons.mic_rounded : Icons.mic_off_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Collapsed speaker banner vs expanded operational controls
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _isExpanded
                ? _buildExpandedControls()
                : (_speakerNotificationText != null
                    ? Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xEE210C35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0x33C9A8D9)),
                        ),
                        child: Text(
                          _speakerNotificationText!,
                          style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      )
                    : const SizedBox.shrink()),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedControls() {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xEE210C35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x44C9A8D9)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Local Mic Mute Toggle
          ValueListenableBuilder<bool>(
            valueListenable: voiceService.localMuted,
            builder: (context, muted, _) {
              return IconButton(
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                icon: Icon(
                  muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                  color: muted ? const Color(0xFFE11D48) : const Color(0xFF10B981),
                  size: 18,
                ),
                onPressed: () {
                  voiceService.setMicActive(muted);
                  _resetInactivityTimer();
                },
              );
            },
          ),
          // Incoming Deafen Toggle
          ValueListenableBuilder<bool>(
            valueListenable: voiceService.localDeafened,
            builder: (context, deaf, _) {
              return IconButton(
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                icon: Icon(
                  deaf ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  color: deaf ? const Color(0xFFE11D48) : Colors.white,
                  size: 18,
                ),
                onPressed: () {
                  voiceService.setDeafenStatus(!deaf);
                  _resetInactivityTimer();
                },
              );
            },
          ),
          // Open Settings / Dashboard
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            icon: const Icon(Icons.dashboard_rounded, color: Color(0xFFFFB800), size: 18),
            onPressed: () {
              _openDashboard(context);
              _resetInactivityTimer();
            },
          ),
          // Disconnect
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            icon: const Icon(Icons.call_end_rounded, color: Color(0xFFE11D48), size: 18),
            onPressed: () {
              voiceService.leaveRoom();
              widget.onDispose();
            },
          ),
        ],
      ),
    );
  }
}
