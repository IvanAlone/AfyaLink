import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';

class EmergencyCallScreen extends StatefulWidget {
  final String backendUrl;
  final String hospitalId;
  final String patientId;
  final String patientName;

  const EmergencyCallScreen({
    super.key,
    required this.backendUrl,
    required this.hospitalId,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<EmergencyCallScreen> createState() => _EmergencyCallScreenState();
}

class _EmergencyCallScreenState extends State<EmergencyCallScreen> {
  Room? _room;
  bool _isConnecting = false;
  bool _isInCall = false;
  bool _isMicMuted = false;
  List<String> _cachedTollFreeLines = ["0800100111", "0800100222", "0800100333"];
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _loadCachedLines();
    _syncHospitalLines();
    _listenToNetworkDrops();
  }

  // 1. Load cached lines from local phone storage (works with 0 internet)
  Future<void> _loadCachedLines() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('lines_${widget.hospitalId}');
    if (saved != null && saved.length >= 3) {
      setState(() => _cachedTollFreeLines = saved);
    }
  }

  // 2. Fetch latest 3 toll-free lines while online and update cache
  Future<void> _syncHospitalLines() async {
    try {
      final res = await http.get(
        Uri.parse('${widget.backendUrl}/hospitals/${widget.hospitalId}/offline-lines'),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final lines = List<String>.from(data['toll_free_lines']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('lines_${widget.hospitalId}', lines);
        setState(() => _cachedTollFreeLines = lines);
      }
    } catch (_) {
      // Offline: rely on existing local cache
    }
  }

  // 3. Monitor internet drops during an active emergency
  void _listenToNetworkDrops() {
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final isOffline = results.contains(ConnectivityResult.none);
      if (isOffline && (_isInCall || _isConnecting)) {
        _triggerCellularFailover(0);
      }
    });
  }

  // 4. Start Video/Audio Emergency Call via Python + LiveKit
  Future<void> _startEmergencyCall() async {
    await [Permission.camera, Permission.microphone, Permission.phone].request();
    setState(() => _isConnecting = true);

    try {
      final response = await http
          .post(
            Uri.parse('${widget.backendUrl}/emergency/start'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'patient_id': widget.patientId,
              'patient_name': widget.patientName,
              'hospital_id': widget.hospitalId,
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) throw Exception("Server unreachable");

      final data = jsonDecode(response.body);
      final room = Room();

      // Listen for sudden LiveKit disconnect due to network loss
      room.events.listen((event) {
        if (event is RoomDisconnectedEvent && _isInCall) {
          _triggerCellularFailover(0);
        }
      });

      await room.connect(data['livekit_url'], data['token']);
      await room.localParticipant?.setCameraEnabled(true);
      await room.localParticipant?.setMicrophoneEnabled(true);

      setState(() {
        _room = room;
        _isConnecting = false;
        _isInCall = true;
      });
    } catch (e) {
      // Internet failed immediately -> switch to toll-free cellular call
      setState(() => _isConnecting = false);
      _triggerCellularFailover(0);
    }
  }

  // 5. Place free cellular call to Hospital Toll-Free Line 1, 2, or 3
  Future<void> _triggerCellularFailover(int lineIndex) async {
    if (lineIndex >= _cachedTollFreeLines.length) return;
    final targetNumber = _cachedTollFreeLines[lineIndex];

    await _room?.disconnect();
    setState(() => _isInCall = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.orange.shade900,
        content: Text("Internet lost! Dialing free hospital line ${lineIndex + 1}: $targetNumber"),
      ),
    );

    // Direct cellular call (requires CALL_PHONE permission on Android)
    await FlutterPhoneDirectCaller.callNumber(targetNumber);
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _room?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remoteParticipants = _room?.remoteParticipants.values.toList() ?? [];

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        title: const Text("Emergency Medical Dispatch"),
        backgroundColor: Colors.red.shade800,
        foregroundColor: Colors.white,
      ),
      body: _isInCall
          ? _buildActiveCallUI(remoteParticipants)
          : _buildStandbyUI(),
    );
  }

  Widget _buildStandbyUI() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emergency_share, size: 80, color: Colors.redAccent),
          const SizedBox(height: 16),
          const Text(
            "Instant Doctor Video & Voice",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "If your data drops, the app automatically switches to a free hospital phone line.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _isConnecting ? null : _startEmergencyCall,
              icon: _isConnecting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Icon(Icons.video_call, size: 30),
              label: Text(
                _isConnecting ? "CONNECTING..." : "START EMERGENCY CALL",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text("Backup Toll-Free Hospital Lines:", style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: List.generate(_cachedTollFreeLines.length, (index) {
              return ActionChip(
                backgroundColor: Colors.grey.shade800,
                label: Text(
                  "Line ${index + 1}: ${_cachedTollFreeLines[index]}",
                  style: const TextStyle(color: Colors.greenAccent),
                ),
                onPressed: () => _triggerCellularFailover(index),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCallUI(List<RemoteParticipant> remotes) {
    VideoTrack? doctorVideo;
    if (remotes.isNotEmpty) {
      final pub = remotes.first.videoTrackPublications.firstOrNull;
      if (pub != null && pub.subscribed) doctorVideo = pub.track;
    }

    return Stack(
      children: [
        // Doctor's Full-Screen Video Feed
        Center(
          child: doctorVideo != null
              ? VideoTrackRenderer(doctorVideo)
              : const Text(
                  "Waiting for on-call doctor to join...",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
        ),
        // Bottom Call Controls + Manual Cellular Switch
        Positioned(
          bottom: 32,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FloatingActionButton(
                heroTag: "mute",
                backgroundColor: _isMicMuted ? Colors.red : Colors.white24,
                onPressed: () async {
                  setState(() => _isMicMuted = !_isMicMuted);
                  await _room?.localParticipant?.setMicrophoneEnabled(!_isMicMuted);
                },
                child: Icon(_isMicMuted ? Icons.mic_off : Icons.mic, color: Colors.white),
              ),
              FloatingActionButton.extended(
                heroTag: "gsm",
                backgroundColor: Colors.orange.shade800,
                onPressed: () => _triggerCellularFailover(0),
                icon: const Icon(Icons.phone_forwarded, color: Colors.white),
                label: const Text("Switch to Free Call", style: TextStyle(color: Colors.white)),
              ),
              FloatingActionButton(
                heroTag: "end",
                backgroundColor: Colors.red.shade700,
                onPressed: () async {
                  await _room?.disconnect();
                  setState(() => _isInCall = false);
                },
                child: const Icon(Icons.call_end, color: Colors.white),
              ),
            ],
          ),
        ),
],
);
}
}