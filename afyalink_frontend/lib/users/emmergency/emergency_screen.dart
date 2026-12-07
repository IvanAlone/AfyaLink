import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';

import '../../core/theme/app_theme.dart';
import 'offline_emergency_screen.dart';

class EmergencyCallScreen extends StatefulWidget {
  final String backendUrl;
  final String? callerId;
  final String callerName;
  final double latitude;
  final double longitude;
  final bool isBystanderMode;

  const EmergencyCallScreen({
    super.key,
    required this.backendUrl,
    required this.callerId,
    required this.callerName,
    required this.latitude,
    required this.longitude,
    this.isBystanderMode = false,
  });

  @override
  State<EmergencyCallScreen> createState() => _EmergencyCallScreenState();
}

class _EmergencyCallScreenState extends State<EmergencyCallScreen> {
  Room? _room;
  EventsListener<RoomEvent>? _roomEventsListener;
  bool _isConnecting = false;
  bool _isInCall = false;
  bool _isMicMuted = false;
  String? _errorMessage;

  Future<void> _startEmergencyCall() async {
    setState(() {
      _isConnecting = true;
      _errorMessage = null;
    });

    Room? connectingRoom;
    EventsListener<RoomEvent>? connectingListener;
    try {
      final response = await http
          .post(
            Uri.parse(
              '${widget.backendUrl}/api/v1/consumer/emergency/sos/video',
            ),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'caller_id': widget.callerId,
              'caller_name': widget.callerName,
              'latitude': widget.latitude,
              'longitude': widget.longitude,
              'is_bystander_mode': widget.isBystanderMode,
            }),
          )
          .timeout(const Duration(seconds: 12));

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw Exception(responseData['detail'] ?? 'Unable to start SOS call.');
      }

      connectingRoom = Room();
      connectingListener = connectingRoom.createListener();
      connectingListener
        ..on<RoomDisconnectedEvent>((_) {
          if (mounted && _isInCall) {
            setState(() {
              _isInCall = false;
              _errorMessage = 'The video connection was interrupted.';
            });
          }
        })
        ..on<ParticipantConnectedEvent>((_) {
          if (mounted) setState(() {});
        })
        ..on<TrackSubscribedEvent>((_) {
          if (mounted) setState(() {});
        })
        ..on<TrackUnsubscribedEvent>((_) {
          if (mounted) setState(() {});
        });

      await connectingRoom.connect(
        responseData['livekit_url'],
        responseData['token'],
      );
      await connectingRoom.localParticipant?.setCameraEnabled(true);
      await connectingRoom.localParticipant?.setMicrophoneEnabled(true);

      if (!mounted) {
        await connectingListener.dispose();
        await connectingRoom.disconnect();
        await connectingRoom.dispose();
        return;
      }
      setState(() {
        _room = connectingRoom;
        _roomEventsListener = connectingListener;
        _isConnecting = false;
        _isInCall = true;
      });
    } catch (error) {
      await connectingListener?.dispose();
      await connectingRoom?.disconnect();
      await connectingRoom?.dispose();
      if (!mounted) return;
      setState(() {
        _isConnecting = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _endCall() async {
    final room = _room;
    final listener = _roomEventsListener;
    if (!mounted) return;
    setState(() {
      _isInCall = false;
      _room = null;
      _roomEventsListener = null;
    });
    await listener?.dispose();
    await room?.disconnect();
    await room?.dispose();
  }

  Future<void> _disposeCallResources() async {
    await _roomEventsListener?.dispose();
    await _room?.dispose();
  }

  @override
  void dispose() {
    unawaited(_disposeCallResources());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remoteParticipants = _room?.remoteParticipants.values.toList() ?? [];

    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      appBar: AppBar(
        title: const Text('Emergency medical dispatch'),
        backgroundColor: AppTheme.emergencyRed,
        foregroundColor: Colors.white,
      ),
      body: _isInCall
          ? _buildActiveCallUI(remoteParticipants)
          : _buildStandbyUI(),
    );
  }

  Widget _buildStandbyUI() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.emergency_share_rounded,
            size: 72,
            color: AppTheme.emergencyRed,
          ),
          const SizedBox(height: 18),
          const Text(
            'Connect to emergency triage',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your location and caller details will be sent to the AfyaLink dispatch API to request a LiveKit session.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 18),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.warningAmber),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.emergencyRed,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: _isConnecting ? null : _startEmergencyCall,
            icon: _isConnecting
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.video_call_rounded),
            label: Text(_isConnecting ? 'CONNECTING…' : 'START VIDEO TRIAGE'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OfflineEmergencyScreen(
                  isBystanderMode: widget.isBystanderMode,
                ),
              ),
            ),
            icon: const Icon(Icons.signal_cellular_connected_no_internet_4_bar),
            label: const Text('Use offline emergency instructions'),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCallUI(List<RemoteParticipant> remotes) {
    VideoTrack? doctorVideo;
    if (remotes.isNotEmpty) {
      final publications = remotes.first.videoTrackPublications;
      for (final publication in publications) {
        if (publication.subscribed && publication.track is VideoTrack) {
          doctorVideo = publication.track as VideoTrack;
          break;
        }
      }
    }

    return Stack(
      children: [
        Center(
          child: doctorVideo != null
              ? VideoTrackRenderer(doctorVideo)
              : const Text(
                  'Waiting for the triage clinician to join…',
                  style: TextStyle(color: Colors.white),
                ),
        ),
        Positioned(
          bottom: 32,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FloatingActionButton(
                heroTag: 'mute',
                onPressed: () async {
                  final muted = !_isMicMuted;
                  await _room?.localParticipant?.setMicrophoneEnabled(!muted);
                  if (mounted) setState(() => _isMicMuted = muted);
                },
                child: Icon(_isMicMuted ? Icons.mic_off : Icons.mic),
              ),
              FloatingActionButton.extended(
                heroTag: 'end',
                backgroundColor: AppTheme.emergencyRed,
                onPressed: _endCall,
                icon: const Icon(Icons.call_end_rounded),
                label: const Text('End call'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
