import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';

/// Looping background music shared by every screen.
///
/// The music follows the app's Sound setting, pauses when the app goes to the
/// background, and resumes when the app comes back to the foreground.
class BackgroundMusic with WidgetsBindingObserver {
  BackgroundMusic._();

  static final BackgroundMusic instance = BackgroundMusic._();

  static const _asset = 'assets/audio/background_music.mp3';
  static const _volume = 0.30;

  final AudioPlayer _player = AudioPlayer();
  Future<void>? _ready;
  bool _enabled = true;
  bool _pausedByLifecycle = false;
  bool _pausedForMedia = false;
  bool _attached = false;

  void attach() {
    if (_attached) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  Future<void> init() => _ready ??= _init();

  Future<void> _init() async {
    try {
      await _player.setAsset(_asset);
      await _player.setLoopMode(LoopMode.one);
      await _player.setVolume(_volume);
    } catch (error, stack) {
      debugPrint('Background music could not be prepared: $error\n$stack');
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    await init();
    if (_enabled && !_pausedByLifecycle && !_pausedForMedia) {
      _play();
    } else {
      await _pause();
    }
  }

  /// Called while a lesson video is playing so the music does not fight with
  /// the video's audio.
  Future<void> pauseForMedia() async {
    _pausedForMedia = true;
    await _pause();
  }

  void resumeAfterMedia() {
    _pausedForMedia = false;
    if (_enabled && !_pausedByLifecycle) _play();
  }

  void _play() {
    if (_player.playing) return;
    if (_player.processingState == ProcessingState.completed) {
      unawaited(_player.seek(Duration.zero).then((_) => _player.play()));
      return;
    }
    // play() completes when playback stops, so don't await it here.
    unawaited(_player.play());
  }

  Future<void> _pause() async {
    try {
      if (_player.playing) await _player.pause();
    } catch (error, stack) {
      debugPrint('Background music could not pause: $error\n$stack');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _pausedByLifecycle = false;
      if (_enabled && !_pausedForMedia) _play();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _pausedByLifecycle = true;
      _pause();
    }
  }
}
