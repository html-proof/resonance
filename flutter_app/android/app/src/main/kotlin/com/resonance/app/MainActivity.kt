package com.resonance.app

import com.ryanheise.audioservice.AudioServiceActivity

/// Shares the FlutterEngine with audio_service so playback, the media
/// notification and media buttons keep working when the UI is closed.
class MainActivity : AudioServiceActivity()
