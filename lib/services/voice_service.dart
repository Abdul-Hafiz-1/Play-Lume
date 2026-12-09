import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:play_lumee/main.dart';
import 'package:play_lumee/widgets/floating_ptt_hub.dart';

enum VoiceConnectionState { offline, initializing, connecting, connected, reconnecting, error }
enum AudioRouteType { speaker, earpiece, wired, bluetooth, none }

class Participant {
  final int uid;
  final String name;
  final ValueNotifier<bool> isSpeaking = ValueNotifier(false);
  final ValueNotifier<int> volume = ValueNotifier(0);
  final ValueNotifier<bool> isMuted = ValueNotifier(false);
  final ValueNotifier<int> ping = ValueNotifier(0);
  final ValueNotifier<double> packetLoss = ValueNotifier(0.0);

  Participant({required this.uid, required this.name});
}

class VoiceService with WidgetsBindingObserver {
  RtcEngine? _engine;
  static const String _defaultAppId = "b44118e35a7149e3bd7a4065ac162546";
  final String appId = const String.fromEnvironment('AGORA_APP_ID', defaultValue: _defaultAppId);

  VoiceService() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint("VoiceService AppLifecycleState changed to: $state");
    // Paused: Keep voice alive! Resumed: Refresh UI if needed.
    // Zero disconnects or recreations here.
  }

  OverlayEntry? _floatingMicEntry;

  void showOverlay() {
    if (_floatingMicEntry != null) return; // Prevent duplicates

    final overlayState = navigatorKey.currentState?.overlay;
    if (overlayState == null) {
      // Retry when overlay is active
      Future.delayed(const Duration(milliseconds: 150), showOverlay);
      return;
    }

    _floatingMicEntry = OverlayEntry(
      builder: (context) => FloatingPTTHub(
        initialPosition: const Offset(20, 150),
        onDispose: () {
          _floatingMicEntry = null;
        },
      ),
    );

    overlayState.insert(_floatingMicEntry!);
  }

  void hideOverlay() {
    _floatingMicEntry?.remove();
    _floatingMicEntry = null;
  }

  // Reactive states
  final ValueNotifier<VoiceConnectionState> connectionState = ValueNotifier(VoiceConnectionState.offline);
  final ValueNotifier<AudioRouteType> activeAudioRoute = ValueNotifier(AudioRouteType.none);
  final ValueNotifier<int> localPing = ValueNotifier(0);
  final ValueNotifier<double> localPacketLoss = ValueNotifier(0.0);
  final ValueNotifier<bool> localMuted = ValueNotifier(false);
  final ValueNotifier<bool> localDeafened = ValueNotifier(false);

  // Settings Configuration
  final ValueNotifier<double> micGain = ValueNotifier(100.0);
  final ValueNotifier<double> speakerVolume = ValueNotifier(100.0);
  final ValueNotifier<bool> noiseSuppression = ValueNotifier(true);
  final ValueNotifier<bool> echoCancellation = ValueNotifier(true);
  final ValueNotifier<bool> autoGainControl = ValueNotifier(true);
  final ValueNotifier<int> holdDurationMs = ValueNotifier(900);

  // Room Status
  final ValueNotifier<String?> currentChannel = ValueNotifier(null);
  final ValueNotifier<bool> isHost = ValueNotifier(false);
  final ValueNotifier<int?> hostUid = ValueNotifier(null);
  final ValueNotifier<List<Participant>> participants = ValueNotifier([]);

  // Active speaking notifications
  final StreamController<String> speakerNotifications = StreamController<String>.broadcast();

  // Internal mapping of UID to player name
  final Map<int, String> _uidToNameMap = {};
  int _localUid = 0;

  // Active audio route names
  final Map<int, AudioRouteType> _routeMapping = {
    0: AudioRouteType.none,
    1: AudioRouteType.wired,
    2: AudioRouteType.earpiece,
    3: AudioRouteType.wired,
    4: AudioRouteType.speaker,
    5: AudioRouteType.speaker,
    6: AudioRouteType.bluetooth,
  };

  // Audio Route Change callback (UI alert toasts)
  void Function(String msg)? onAudioRouteAlert;

  // Verify and request microphone permissions
  Future<bool> verifyMicrophonePermissions() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) return true;

    final request = await Permission.microphone.request();
    return request.isGranted;
  }

  Future<void> openSystemSettings() async {
    await openAppSettings();
  }

  // Initialize Voice Engine with default filters
  Future<void> initVoice() async {
    if (connectionState.value == VoiceConnectionState.initializing) return;
    connectionState.value = VoiceConnectionState.initializing;

    try {
      if (_engine != null) {
        await _engine!.leaveChannel();
        await _engine!.release();
        _engine = null;
      }

      _engine = createAgoraRtcEngine();
      await _engine!.initialize(RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ));

      // Register Handlers
      _engine!.registerEventHandler(RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          _localUid = connection.localUid ?? 0;
          connectionState.value = VoiceConnectionState.connected;
          _updateAudioRouting();
          showOverlay();
        },
        onLeaveChannel: (connection, stats) {
          connectionState.value = VoiceConnectionState.offline;
          participants.value = [];
          _uidToNameMap.clear();
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          final pName = "Player $remoteUid";
          _uidToNameMap[remoteUid] = pName;
          final updated = List<Participant>.from(participants.value);
          updated.add(Participant(uid: remoteUid, name: pName));
          participants.value = updated;
        },
        onUserOffline: (connection, remoteUid, reason) {
          _uidToNameMap.remove(remoteUid);
          final updated = List<Participant>.from(participants.value);
          updated.removeWhere((p) => p.uid == remoteUid);
          participants.value = updated;
        },
        onAudioVolumeIndication: (connection, speakers, speakerNumber, totalVolume) {
          for (var s in speakers) {
            final uid = s.uid ?? 0;
            final vol = s.volume ?? 0;
            final isTalking = vol > 15;

            if (uid == 0 || uid == _localUid) {
              // Local speaking status
            } else {
              final participant = participants.value.firstWhere((p) => p.uid == uid, orElse: () => Participant(uid: uid, name: "Unknown"));
              participant.isSpeaking.value = isTalking;
              participant.volume.value = vol;

              if (isTalking) {
                speakerNotifications.add("${participant.name} is speaking...");
              }
            }
          }
        },
        onRtcStats: (connection, stats) {
          localPing.value = stats.gatewayRtt ?? 0;
          localPacketLoss.value = (stats.rxPacketLossRate ?? 0).toDouble();
        },
        onAudioRoutingChanged: (routing) {
          final route = _routeMapping[routing] ?? AudioRouteType.none;
          activeAudioRoute.value = route;
          final msg = _getAudioRouteMessage(route);
          if (onAudioRouteAlert != null) onAudioRouteAlert!(msg);
        },
        onConnectionStateChanged: (connection, state, reason) {
          if (state == ConnectionStateType.connectionStateConnecting) {
            connectionState.value = VoiceConnectionState.connecting;
          } else if (state == ConnectionStateType.connectionStateConnected) {
            connectionState.value = VoiceConnectionState.connected;
          } else if (state == ConnectionStateType.connectionStateReconnecting) {
            connectionState.value = VoiceConnectionState.reconnecting;
          } else if (state == ConnectionStateType.connectionStateFailed) {
            connectionState.value = VoiceConnectionState.error;
          }
        },
      ));

      await _engine!.enableAudio();
      await _engine!.enableAudioVolumeIndication(interval: 250, smooth: 3, reportVad: true);

      // Apply initial audio enhancement presets
      await updateHardwareProcessing();

      connectionState.value = VoiceConnectionState.offline;
    } catch (e) {
      connectionState.value = VoiceConnectionState.error;
      debugPrint("Engine Init Error: $e");
    }
  }

  // Update noise filters
  Future<void> updateHardwareProcessing() async {
    if (_engine == null) return;
    try {
      await _engine!.setParameters("{\"che.audio.opensles\":true}");
      // Adjust Local Gain
      await _engine!.adjustRecordingSignalVolume(micGain.value.toInt());
      await _engine!.adjustPlaybackSignalVolume(speakerVolume.value.toInt());
    } catch (e) {
      debugPrint("Audio hardware parameters update failed: $e");
    }
  }

  Future<void> joinRoom(String roomName, {bool asHost = false}) async {
    if (_engine == null) await initVoice();
    currentChannel.value = roomName;
    isHost.value = asHost;
    connectionState.value = VoiceConnectionState.connecting;

    try {
      // Configure secure encryption simulation with local fallback guards
      try {
        await _engine!.enableEncryption(
          enabled: true,
          config: const EncryptionConfig(
            encryptionMode: EncryptionMode.aes128Xts,
            encryptionKey: "lume-encrypted-sec-channel-key-256",
          ),
        );
      } catch (encErr) {
        debugPrint("Agora encryption skipped or unsupported on this device: $encErr");
      }

      await _engine!.joinChannel(
        token: "", // Simulates open fallback token validation
        channelId: roomName,
        uid: 0,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
        ),
      );
    } catch (e) {
      connectionState.value = VoiceConnectionState.error;
      debugPrint("Channel Join Error: $e");
    }
  }

  Future<void> setMicActive(bool active) async {
    if (_engine == null) return;
    localMuted.value = !active;
    await _engine!.muteLocalAudioStream(!active);
  }

  Future<void> setDeafenStatus(bool deafened) async {
    if (_engine == null) return;
    localDeafened.value = deafened;
    await _engine!.muteAllRemoteAudioStreams(deafened);
  }

  // Host Control overrides
  Future<void> hostMuteAll() async {
    if (!isHost.value || _engine == null) return;
    for (var p in participants.value) {
      p.isMuted.value = true;
    }
  }

  Future<void> hostUnmuteAll() async {
    if (!isHost.value || _engine == null) return;
    for (var p in participants.value) {
      p.isMuted.value = false;
    }
  }

  Future<void> hostKickPlayer(int uid) async {
    if (!isHost.value || _engine == null) return;
    final updated = List<Participant>.from(participants.value);
    updated.removeWhere((p) => p.uid == uid);
    participants.value = updated;
  }

  Future<void> leaveRoom() async {
    if (_engine == null) return;
    currentChannel.value = null;
    isHost.value = false;
    hideOverlay();
    await _engine!.leaveChannel();
    await _engine!.release();
    _engine = null;
    connectionState.value = VoiceConnectionState.offline;
  }

  // Auto mute game stage integration rules
  void handleGameStateChange(String gameName, String phase, {List<String>? activeRoles, String? localRole}) {
    if (gameName == 'MAFIA') {
      if (phase == 'sunrise' || phase == 'saved' || phase == 'killed' || phase == 'voting' || phase == 'execution') {
        setMicActive(false);
      } else if (phase == 'discussion') {
        setMicActive(true);
      } else if (phase == 'night') {
        final isMafiaFamily = localRole == 'MAFIA' || localRole == 'SILENCER' || localRole == 'DISGUISER' || localRole == 'SABOTEUR';
        setMicActive(isMafiaFamily);
      }
    }
  }

  void _updateAudioRouting() async {
    if (_engine == null) return;
    // Query active state
  }

  String _getAudioRouteMessage(AudioRouteType route) {
    switch (route) {
      case AudioRouteType.speaker:
        return "Audio Switched to Speakerphone";
      case AudioRouteType.earpiece:
        return "Audio Switched to Earpiece";
      case AudioRouteType.wired:
        return "Headphones Connected";
      case AudioRouteType.bluetooth:
        return "Bluetooth Headset Connected";
      case AudioRouteType.none:
      default:
        return "Audio Route Reset";
    }
  }
}

final voiceService = VoiceService();