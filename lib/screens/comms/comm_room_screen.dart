import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/lume_typography.dart';
import '../games/mafia_noir_widgets.dart';
import '../../services/voice_service.dart';

class CommRoomScreen extends StatefulWidget {
  final String roomCode;
  const CommRoomScreen({super.key, required this.roomCode});

  @override
  State<CommRoomScreen> createState() => _CommRoomScreenState();
}

class _CommRoomScreenState extends State<CommRoomScreen> {
  bool _isJoined = false;
  bool _loading = false;
  bool _showSettings = false;

  @override
  void initState() {
    super.initState();
    _isJoined = voiceService.connectionState.value == VoiceConnectionState.connected;
    voiceService.connectionState.addListener(_onConnectionStateChanged);
  }

  @override
  void dispose() {
    voiceService.connectionState.removeListener(_onConnectionStateChanged);
    super.dispose();
  }

  void _onConnectionStateChanged() {
    if (mounted) {
      setState(() {
        _isJoined = voiceService.connectionState.value == VoiceConnectionState.connected;
      });
    }
  }

  Future<void> _connect() async {
    setState(() => _loading = true);
    final granted = await voiceService.verifyMicrophonePermissions();
    if (!granted) {
      setState(() => _loading = false);
      _showPermissionDeniedDialog();
      return;
    }

    await voiceService.initVoice();
    await voiceService.joinRoom(widget.roomCode, asHost: true);
    if (mounted) {
      setState(() {
        _isJoined = true;
        _loading = false;
      });
      HapticFeedback.heavyImpact();
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF11051D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0x33E11D48)),
        ),
        title: const Text("MICROPHONE REQUIRED", style: TextStyle(color: Color(0xFFF8EAFF), fontWeight: FontWeight.bold)),
        content: const Text(
          "Microphone authorization is needed to communicate with your operatives. Please enable microphone permissions in your system settings.",
          style: TextStyle(color: Color(0xFFC9A8D9)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Color(0xFFC9A8D9))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              voiceService.openSystemSettings();
            },
            child: const Text("OPEN SETTINGS", style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _copyRoomCode() async {
    await Clipboard.setData(ClipboardData(text: widget.roomCode));
    HapticFeedback.mediumImpact();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Room code '${widget.roomCode}' copied to clipboard!"),
          backgroundColor: const Color(0xFF210C35),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _shareInvite() async {
    await Clipboard.setData(ClipboardData(
      text: "Join my Play Lume voice channel!\nRoom Code: ${widget.roomCode}",
    ));
    HapticFeedback.mediumImpact();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invite details copied to clipboard!"),
          backgroundColor: const Color(0xFF210C35),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0214),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFF8EAFF)),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  Text(
                    _isJoined ? "COMMS CONTROL ROOM" : "CONNECT AUDIO",
                    style: const TextStyle(
                      color: Color(0xFFF8EAFF),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontFamily: LumeTypography.headingFamily,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _showSettings ? Icons.dashboard_rounded : Icons.settings_rounded,
                      color: const Color(0xFFFFB800),
                    ),
                    onPressed: () {
                      setState(() {
                        _showSettings = !_showSettings;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Expanded(
                child: _isJoined
                    ? (_showSettings ? _buildSettingsTab() : _buildDashboardTab())
                    : _buildConnectPrompt(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConnectPrompt() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: MafiaNoirCard(
          isNight: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.graphic_eq_rounded, color: Color(0xFFFFB800), size: 72),
              const SizedBox(height: 18),
              const Text(
                "COMMS CHANNEL CODE",
                style: TextStyle(color: Color(0xFFF8EAFF), fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                widget.roomCode.toUpperCase(),
                style: const TextStyle(color: Color(0xFFFFB800), fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 4),
              ),
              const SizedBox(height: 16),
              const Text(
                "Connect to the voice lobby to communicate securely. Once joined, a draggable communication hub floats over your game screen.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 24),
              MafiaPrimaryButton(
                label: _loading ? "ESTABLISHING LUME LINK..." : "CONNECT TO CHANNEL",
                onPressed: _loading ? null : _connect,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardTab() {
    return Column(
      children: [
        // Connection Info Card
        ValueListenableBuilder<VoiceConnectionState>(
          valueListenable: voiceService.connectionState,
          builder: (context, connState, _) {
            final color = _getConnColor(connState);
            final statusStr = _getConnStatusText(connState);

            return MafiaNoirCard(
              isNight: false,
              padding: const EdgeInsets.all(16),
              borderGlowColor: color.withOpacity(0.35),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusStr,
                        style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        "AES-256 SECURED CHANNEL",
                        style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ValueListenableBuilder<int>(
                    valueListenable: voiceService.localPing,
                    builder: (context, ping, _) {
                      return Text(
                        "${ping}ms",
                        style: const TextStyle(color: Color(0xFFFFB800), fontSize: 12, fontWeight: FontWeight.w900),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // Participant Grid
        Expanded(
          child: MafiaNoirCard(
            isNight: false,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "OPERATIVES LIST",
                  style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ValueListenableBuilder<List<Participant>>(
                    valueListenable: voiceService.participants,
                    builder: (context, list, _) {
                      if (list.isEmpty) {
                        return const Center(
                          child: Text("Waiting for other operatives to establish links...", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 12)),
                        );
                      }

                      return GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.6,
                        ),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final participant = list[index];
                          return _buildParticipantCard(participant);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Host administration Panel (visible if isHost is true)
        ValueListenableBuilder<bool>(
          valueListenable: voiceService.isHost,
          builder: (context, host, _) {
            if (!host) return const SizedBox.shrink();
            return MafiaNoirCard(
              isNight: false,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              borderGlowColor: const Color(0xFFFFB800).withOpacity(0.3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("HOST OPERATIONS PANEL", style: TextStyle(color: Color(0xFFFFB800), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: MafiaPrimaryButton(
                          label: "MUTE ALL",
                          onPressed: () {
                            voiceService.hostMuteAll();
                            HapticFeedback.lightImpact();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MafiaSecondaryButton(
                          label: "UNMUTE ALL",
                          onPressed: () {
                            voiceService.hostUnmuteAll();
                            HapticFeedback.lightImpact();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // Shared controls deck (Copy, Share, Disconnect, Launch Hub)
        MafiaNoirCard(
          isNight: false,
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: MafiaSecondaryButton(
                      label: "COPY CODE",
                      onPressed: _copyRoomCode,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MafiaSecondaryButton(
                      label: "SHARE LINK",
                      onPressed: _shareInvite,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: MafiaDangerButton(
                      label: "DISCONNECT",
                      onPressed: () {
                        voiceService.leaveRoom();
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MafiaPrimaryButton(
                      label: "LAUNCH HUB",
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          MafiaNoirCard(
            isNight: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("VOIP SIGNAL BALANCER", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                const SizedBox(height: 16),

                _buildSliderRow("MIC CAPTURE GAIN", voiceService.micGain),
                const SizedBox(height: 12),
                _buildSliderRow("SPEAKER LEVEL", voiceService.speakerVolume),
                const SizedBox(height: 12),
                _buildStepperRow("HOLD DURATION", voiceService.holdDurationMs, suffix: "ms", step: 100),
                const SizedBox(height: 20),

                const Text("DSP HARDWARE PROCESSING", style: TextStyle(color: Color(0xFFC9A8D9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                const SizedBox(height: 10),
                _buildSwitchTile("Noise Suppression (ANS)", voiceService.noiseSuppression),
                _buildSwitchTile("Echo Cancellation (AEC)", voiceService.echoCancellation),
                _buildSwitchTile("Auto Gain Control (AGC)", voiceService.autoGainControl),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String label, ValueNotifier<bool> notifier) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, active, _) {
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 13, fontWeight: FontWeight.w700)),
          value: active,
          activeColor: const Color(0xFFFFB800),
          onChanged: (val) {
            notifier.value = val;
            voiceService.updateHardwareProcessing();
          },
        );
      },
    );
  }

  Widget _buildSliderRow(String label, ValueNotifier<double> notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 12, fontWeight: FontWeight.w900)),
            ValueListenableBuilder<double>(
              valueListenable: notifier,
              builder: (context, val, _) => Text("${val.toInt()}%", style: const TextStyle(color: Color(0xFFFFB800), fontSize: 12, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
        ValueListenableBuilder<double>(
          valueListenable: notifier,
          builder: (context, val, _) {
            return Slider(
              value: val,
              min: 0.0,
              max: 100.0,
              activeColor: const Color(0xFFFFB800),
              inactiveColor: const Color(0x33C9A8D9),
              onChanged: (newVal) {
                notifier.value = newVal;
                voiceService.updateHardwareProcessing();
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildStepperRow(String label, ValueNotifier<int> notifier, {required String suffix, required int step}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 12, fontWeight: FontWeight.w900)),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline_rounded, color: Color(0xFFC9A8D9), size: 18),
              onPressed: () {
                if (notifier.value > 100) {
                  notifier.value -= step;
                }
              },
            ),
            ValueListenableBuilder<int>(
              valueListenable: notifier,
              builder: (context, val, _) => Text("$val$suffix", style: const TextStyle(color: Color(0xFFFFB800), fontSize: 13, fontWeight: FontWeight.w900)),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFC9A8D9), size: 18),
              onPressed: () {
                if (notifier.value < 2000) {
                  notifier.value += step;
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildParticipantCard(Participant p) {
    return ValueListenableBuilder<bool>(
      valueListenable: p.isSpeaking,
      builder: (context, speaking, _) {
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF210C35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: speaking ? const Color(0xFF00CED1) : const Color(0x33C9A8D9),
              width: speaking ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF8B5CF6)),
                child: Text(
                  speaking ? "🔊" : "👤",
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFFF8EAFF), fontSize: 12, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    ValueListenableBuilder<int>(
                      valueListenable: p.ping,
                      builder: (context, ping, _) => Text(
                        "${ping}ms",
                        style: const TextStyle(color: Color(0xFFC9A8D9), fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: p.isMuted,
                builder: (context, muted, _) {
                  if (!muted) return const SizedBox.shrink();
                  return const Icon(Icons.mic_off_rounded, color: Color(0xFFE11D48), size: 14);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getConnColor(VoiceConnectionState s) {
    switch (s) {
      case VoiceConnectionState.connected:
        return const Color(0xFF10B981);
      case VoiceConnectionState.connecting:
      case VoiceConnectionState.reconnecting:
        return const Color(0xFFFFB800);
      case VoiceConnectionState.initializing:
        return const Color(0xFF8B5CF6);
      case VoiceConnectionState.error:
        return const Color(0xFFE11D48);
      case VoiceConnectionState.offline:
      default:
        return Colors.grey;
    }
  }

  String _getConnStatusText(VoiceConnectionState s) {
    switch (s) {
      case VoiceConnectionState.connected:
        return "CONNECTED";
      case VoiceConnectionState.connecting:
        return "CONNECTING UPLINK...";
      case VoiceConnectionState.reconnecting:
        return "REESTABLISHING CONNECTION...";
      case VoiceConnectionState.initializing:
        return "INITIALIZING AUDIO ENGINE...";
      case VoiceConnectionState.error:
        return "LINK FAILURE ERROR";
      case VoiceConnectionState.offline:
      default:
        return "OFFLINE";
    }
  }
}
