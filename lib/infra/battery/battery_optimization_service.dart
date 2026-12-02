import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class BatteryOptimizationService {
  bool get isSupported;

  Future<bool> isUnrestricted();

  Future<void> openBatterySettings();
}

class MethodChannelBatteryOptimizationService
    implements BatteryOptimizationService {
  static const _channel = MethodChannel('com.om1cael.hidroly/battery-settings');

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<bool> isUnrestricted() async {
    final isUnrestricted = await _channel.invokeMethod<bool>('isUnrestricted');
    if (isUnrestricted == null) {
      throw StateError('Android did not return the battery optimization state.');
    }

    return isUnrestricted;
  }

  @override
  Future<void> openBatterySettings() async {
    await _channel.invokeMethod<void>('openBatterySettings');
  }
}

final batteryOptimizationServiceProvider = Provider<BatteryOptimizationService>(
  (ref) => MethodChannelBatteryOptimizationService(),
);
