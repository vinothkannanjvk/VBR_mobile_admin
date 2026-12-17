import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Abstraction for monitoring device internet connectivity changes.
/// Used by banner ads to pause wasted retries offline and trigger immediate
/// reload when internet connectivity is restored.
abstract class INetworkConnectivityService {
  Stream<bool> get onConnectivityChanged;
  Future<bool> isConnected();
}

/// Platform-backed Android connectivity monitor using `ConnectivityManager`
/// via `MainActivity`, falling back cleanly to connected state in Web/tests.
class NetworkConnectivityService implements INetworkConnectivityService {
  static const EventChannel _eventChannel =
      EventChannel('com.vbr.app/network_status');
  static const MethodChannel _methodChannel =
      MethodChannel('com.vbr.app/network_status_check');

  NetworkConnectivityService._();
  static final NetworkConnectivityService instance = NetworkConnectivityService._();

  Stream<bool>? _broadcastStream;

  @override
  Stream<bool> get onConnectivityChanged {
    if (kIsWeb || Get.testMode) {
      return const Stream<bool>.empty();
    }
    _broadcastStream ??= _eventChannel
        .receiveBroadcastStream()
        .map((event) => event == true)
        .distinct()
        .asBroadcastStream(onCancel: (sub) => sub.cancel())
        .handleError((_) {});
    return _broadcastStream!;
  }

  @override
  Future<bool> isConnected() async {
    if (kIsWeb || Get.testMode) return true;
    try {
      final res = await _methodChannel.invokeMethod<bool>('isConnected');
      return res ?? true;
    } catch (_) {
      return true;
    }
  }
}
