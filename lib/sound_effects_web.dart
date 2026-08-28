import 'dart:js' as js;

class SoundEffects {
  static js.JsObject? _audioContext;

  static void expenseAdded() => _play([523, 659, 784]);
  static void paymentMarked() => _play([392, 523, 659, 784]);

  static void _play(List<int> notes) {
    final audioContext = _audioContext ??= js.JsObject(js.context['AudioContext'], const []);
    audioContext.callMethod('resume', const []);
    var offset = (audioContext['currentTime'] as num).toDouble();
    for (final note in notes) {
      final oscillator = audioContext.callMethod('createOscillator', const []) as js.JsObject;
      final gain = audioContext.callMethod('createGain', const []) as js.JsObject;
      oscillator['type'] = 'sine';
      (oscillator['frequency'] as js.JsObject)['value'] = note.toDouble();
      final gainParam = gain['gain'] as js.JsObject;
      gainParam.callMethod('setValueAtTime', [0.0001, offset]);
      gainParam.callMethod('linearRampToValueAtTime', [0.12, offset + 0.015]);
      gainParam.callMethod('exponentialRampToValueAtTime', [0.0001, offset + 0.18]);
      oscillator.callMethod('connect', [gain]);
      gain.callMethod('connect', [audioContext['destination']]);
      oscillator.callMethod('start', [offset]);
      oscillator.callMethod('stop', [offset + 0.2]);
      offset += 0.1;
    }
  }
}
