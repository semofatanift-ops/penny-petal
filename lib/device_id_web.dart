import 'dart:html' as html;
import 'dart:math';

String getOrCreateDeviceId() {
  const storageKey = 'cute_budget_device_id';
  final storage = html.window.localStorage;
  final existing = storage[storageKey];
  if (existing != null && existing.isNotEmpty) return existing;

  final random = Random.secure();
  final id = List.generate(24, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  storage[storageKey] = id;
  return id;
}
