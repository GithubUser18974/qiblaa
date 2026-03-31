import 'dart:io';

import 'package:flutter/services.dart';

/// Android-only MethodChannel interface for ringer/DND management.
/// Hidden on iOS.
class AudioManagerService {
  static const _channel = MethodChannel('com.onelinkwallet.qibla/audio');

  /// Whether this feature is available on the current platform.
  static bool get isAvailable => Platform.isAndroid;

  /// Set ringer mode: 0 = silent, 1 = vibrate, 2 = normal.
  static Future<bool> setRingerMode(int mode) async {
    if (!isAvailable) return false;
    try {
      return await _channel.invokeMethod('setRingerMode', {'mode': mode});
    } on PlatformException {
      return false;
    }
  }

  /// Get current ringer mode.
  static Future<int> getRingerMode() async {
    if (!isAvailable) return 2;
    try {
      return await _channel.invokeMethod('getRingerMode');
    } on PlatformException {
      return 2;
    }
  }

  /// Check if DND access is granted.
  static Future<bool> hasDndPermission() async {
    if (!isAvailable) return false;
    try {
      return await _channel.invokeMethod('hasDndPermission');
    } on PlatformException {
      return false;
    }
  }

  /// Open DND access settings page.
  static Future<void> openDndSettings() async {
    if (!isAvailable) return;
    try {
      await _channel.invokeMethod('openDndSettings');
    } on PlatformException {
      // Ignore
    }
  }

  /// Save current ringer mode and switch to silent.
  static Future<bool> silenceDevice() async {
    if (!isAvailable) return false;
    try {
      return await _channel.invokeMethod('silenceDevice');
    } on PlatformException {
      return false;
    }
  }

  /// Restore previously saved ringer mode.
  static Future<bool> restoreRingerMode() async {
    if (!isAvailable) return false;
    try {
      return await _channel.invokeMethod('restoreRingerMode');
    } on PlatformException {
      return false;
    }
  }
}
