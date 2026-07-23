import 'package:flutter/material.dart';
import '../../core/navigation.dart';
import 'package:camera/camera.dart';
import 'package:gal/gal.dart'; 
import 'package:flutter/services.dart'; 
import 'dart:async';
import 'dart:io';
import '../../core/theme/lume_typography.dart';

class DontGetCaughtScreen extends StatefulWidget {
  final List<String> players;
  const DontGetCaughtScreen({super.key, required this.players});

  @override
  State<DontGetCaughtScreen> createState() => _DontGetCaughtScreenState();
}

class _DontGetCaughtScreenState extends State<DontGetCaughtScreen> {
  String _gamePhase = 'setup'; 
  int _totalRounds = 1;
  int _currentRound = 1;
  String _mode = 'time'; 
  double _limit = 15; 

  String? _seeker;
  Map<String, int> _totalCaughtCounts = {}; 

  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isTakingPhoto = false;

  List<XFile> _capturedImages = [];
  Timer? _timer;
  int _timeLeft = 0;

  int _currentReviewIndex = 0;
  List<String> _currentlySelectedInPhoto = [];

  final List<String> _emojiPool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀'
  ];

  String _getEmojiForIndex(int index) {
    return _emojiPool[index % _emojiPool.length];
  }

  @override
  void initState() {
    super.initState();
    _totalRounds = widget.players.length; 
    if (widget.players.isNotEmpty) {
      _seeker = widget.players.first;
    }
    for (var player in widget.players) {
      _totalCaughtCounts[player] = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  void _setupNextRound() {
    int seekerIndex = (_currentRound - 1) % widget.players.length;
    setState(() {
      _seeker = widget.players[seekerIndex];
      _capturedImages.clear();
      _gamePhase = 'round_setup';
    });
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(_cameras![0], ResolutionPreset.medium, enableAudio: false);
        await _cameraController!.initialize();
        setState(() {
          _isCameraInitialized = true;
          _gamePhase = 'capturing';
        });
        if (_mode == 'time') {
          _timeLeft = _limit.toInt();
          _startTimer();
        }
      }
    } catch (e) {
      _showError("Failed to initialize camera: $e");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _timeLeft--;
          if (_timeLeft <= 0) {
            _finishCapturing();
          }
        });
      }
    });
  }

  Future<void> _takePhoto() async {
    if (!_isCameraInitialized || _cameraController == null || _isTakingPhoto) return;
    
    HapticFeedback.mediumImpact();
    setState(() => _isTakingPhoto = true);
    try {
      XFile file = await _cameraController!.takePicture();
      setState(() {
        _capturedImages.add(file);
      });
      if (_mode == 'pics' && _capturedImages.length >= _limit.toInt()) {
        _finishCapturing();
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      if (mounted) setState(() => _isTakingPhoto = false);
    }
  }

  void _finishCapturing() {
    _timer?.cancel();
    _cameraController?.dispose();
    setState(() {
      _isCameraInitialized = false;
      if (_capturedImages.isEmpty) {
        _gamePhase = 'round_results'; 
      } else {
        _gamePhase = 'review';
        _currentReviewIndex = 0;
        _currentlySelectedInPhoto = [];
      }
    });
  }

  Future<void> _downloadCurrentPhoto() async {
    try {
      bool hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) await Gal.requestAccess(toAlbum: true);
      String path = _capturedImages[_currentReviewIndex].path;
      await Gal.putImage(path);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Photo saved!"), backgroundColor: Color(0xFF10B981)));
    } catch (e) {
      _showError("Failed: $e");
    }
  }

  void _saveReviewAndNext() {
    for (String player in _currentlySelectedInPhoto) {
      _totalCaughtCounts[player] = (_totalCaughtCounts[player] ?? 0) + 1;
    }
    setState(() {
      if (_currentReviewIndex < _capturedImages.length - 1) {
        _currentReviewIndex++;
        _currentlySelectedInPhoto = [];
      } else {
        _gamePhase = 'round_results';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF1E3FF),
              Color(0xFFD8BCFF),
              Color(0xFF9B63E8),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -150,
              left: -100,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.30),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40.0 : 24.0,
                      vertical: isDesktop ? 36.0 : 24.0,
                    ),
                    child: _buildCurrentPhase(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPhase() {
    switch (_gamePhase) {
      case 'setup': return _buildSetupPhase();
      case 'round_setup': return _buildRoundSetupPhase();
      case 'capturing': return _buildCapturePhase();
      case 'review': return _buildReviewPhase();
      case 'round_results': return _buildRoundResultsPhase();
      case 'final_results': return _buildFinalResultsPhase();
      default: return const Center(child: CircularProgressIndicator(color: Color(0xFF2F0A68)));
    }
  }

  Widget _buildSetupPhase() {
    return Column(
      children: [
        _buildHeader("SETUP GAME", "GAME PARAMETERS"),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _modeTile('time', Icons.timer_rounded, "Time Attack")),
            const SizedBox(width: 12),
            Expanded(child: _modeTile('pics', Icons.photo_camera_rounded, "Photo Limit")),
          ],
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _mode == 'time' ? "Time Limit" : "Photo Limit", 
                    style: const TextStyle(color: Color(0xFF2F0A68), fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    _mode == 'time' ? "${_limit.toInt()}s" : "${_limit.toInt()} pics",
                    style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFFFFB800),
                  inactiveTrackColor: const Color(0x33805AB8),
                  trackHeight: 6,
                  thumbColor: const Color(0xFFFFB800),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                ),
                child: Slider(
                  value: _limit, min: 5, max: 60, divisions: 11,
                  onChanged: (val) => setState(() => _limit = val),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Rounds", 
                    style: TextStyle(color: Color(0xFF2F0A68), fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    "$_totalRounds rounds",
                    style: const TextStyle(color: Color(0xFF76539B), fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFFFFB800),
                  inactiveTrackColor: const Color(0x33805AB8),
                  trackHeight: 6,
                  thumbColor: const Color(0xFFFFB800),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                ),
                child: Slider(
                  value: _totalRounds.toDouble(), min: 1, max: (widget.players.length * 2).toDouble(),
                  onChanged: (val) => setState(() => _totalRounds = val.toInt()),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _buildActionBtn('Confirm Settings', _setupNextRound),
      ],
    );
  }

  Widget _modeTile(String mode, IconData icon, String label) {
    bool isSel = _mode == mode;
    return GestureDetector(
      onTap: () => setState(() { _mode = mode; _limit = mode == 'time' ? 15 : 10; }),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSel ? const Color(0x338B5CF6) : const Color(0x66FFFFFF),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: isSel ? const Color(0xFF8B5CF6) : const Color(0x66FFFFFF), width: 1.2),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSel ? const Color(0xFF2F0A68) : const Color(0xFF76539B), size: 24),
            const SizedBox(height: 8),
            Text(
              label, 
              style: TextStyle(
                color: const Color(0xFF2F0A68), 
                fontWeight: isSel ? FontWeight.w900 : FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundSetupPhase() {
    return Column(
      children: [
        _buildHeader("ROUND $_currentRound", "PREPARE SEEKER"),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F2F0C7A),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              const Icon(Icons.security_rounded, size: 64, color: Color(0xFF8B5CF6)),
              const SizedBox(height: 18),
              Text(
                "Seeker: ${_seeker?.toUpperCase()}",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
              ),
              const SizedBox(height: 10),
              const Text(
                "Seeker: Put on your blindfold now. \n\nEveryone else: Hide!", 
                textAlign: TextAlign.center, 
                style: TextStyle(color: Color(0xFF76539B), fontSize: 14, height: 1.4, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const Spacer(),
        _buildActionBtn("Blindfold On - Start!", _initCamera),
      ],
    );
  }

  Widget _buildCapturePhase() {
    if (!_isCameraInitialized || _cameraController == null) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        _buildHeader("LIVE CAPTURE", "TAP TO TAKE PHOTO"),
        const SizedBox(height: 16),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24), 
                  child: CameraPreview(_cameraController!),
                ),
              ),
              Positioned.fill(
                child: GestureDetector(
                  onTap: _takePhoto,
                  child: Container(
                    color: Colors.black.withOpacity(0.01), 
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xD9000000), borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            _mode == 'time' ? "TIME: $_timeLeft s" : "PHOTOS: ${_capturedImages.length}/${_limit.toInt()}", 
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewPhase() {
    XFile currentImage = _capturedImages[_currentReviewIndex];
    List<String> targets = widget.players.where((p) => p != _seeker).toList();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.45),
                  border: Border.all(color: Colors.white.withOpacity(0.50)),
                ),
                child: const Center(
                  child: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2F0C7A), size: 18),
                ),
              ),
            ),
            Text(
              "Review ${_currentReviewIndex + 1}/${_capturedImages.length}",
              style: const TextStyle(color: Color(0xFF2F0A68), fontWeight: FontWeight.w900, fontSize: 16),
            ),
            IconButton(
              icon: const Icon(Icons.download_rounded, color: Color(0xFF8B5CF6), size: 24), 
              onPressed: _downloadCurrentPhoto,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24), 
            child: Image.file(File(currentImage.path), fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Who was caught?", 
          style: TextStyle(color: Color(0xFF76539B), fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8, 
          runSpacing: 8,
          children: targets.map((p) {
            bool selected = _currentlySelectedInPhoto.contains(p);
            return FilterChip(
              label: Text(p), 
              selected: selected, 
              selectedColor: const Color(0xFF8B5CF6).withOpacity(0.20),
              checkmarkColor: const Color(0xFF8B5CF6),
              labelStyle: TextStyle(color: const Color(0xFF2F0A68), fontWeight: selected ? FontWeight.w900 : FontWeight.w700),
              onSelected: (s) => setState(() => s ? _currentlySelectedInPhoto.add(p) : _currentlySelectedInPhoto.remove(p)),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _buildActionBtn("Next Photo", _saveReviewAndNext),
      ],
    );
  }

  Widget _buildRoundResultsPhase() {
    return Column(
      children: [
        _buildHeader("ROUND COMPLETE", "LEADERBOARD"),
        const SizedBox(height: 20),
        _buildLeaderboard(),
        const SizedBox(height: 16),
        _buildActionBtn("Continue", () { 
          if (_currentRound < _totalRounds) { 
            _currentRound++; 
            _setupNextRound(); 
          } else { 
            setState(() => _gamePhase = 'final_results'); 
          } 
        }),
      ],
    );
  }

  Widget _buildFinalResultsPhase() {
    return Column(
      children: [
        _buildHeader("FINAL STANDINGS", "GAME RESULTS"),
        const SizedBox(height: 20),
        _buildLeaderboard(),
        const SizedBox(height: 16),
        _buildActionBtn("Return to HQ", () => AppNavigation.goHome(context)),
      ],
    );
  }

  Widget _buildLeaderboard() {
    List<MapEntry<String, int>> sorted = _totalCaughtCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Expanded(
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        itemCount: sorted.length,
        itemBuilder: (context, index) {
          final entry = sorted[index];
          final pIndex = widget.players.indexOf(entry.key);
          final emoji = _getEmojiForIndex(pIndex);

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0x66FFFFFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0x66FFFFFF), width: 1.0),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                    ),
                    shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entry.key.toUpperCase(), 
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2F0A68)),
                  ),
                ),
                Text(
                  "${entry.value} Caught", 
                  style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.w900),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(String title, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.45),
                  border: Border.all(color: Colors.white.withOpacity(0.50)),
                ),
                child: const Center(
                  child: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2F0C7A), size: 18),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF76539B),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    style: const TextStyle(
                      color: Color(0xFF2F0A68),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      fontFamily: LumeTypography.headingFamily,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE66D), Color(0xFFFFB800)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33FFB800),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFF2B0759), fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.5),
        ),
      ),
    );
  }
}
