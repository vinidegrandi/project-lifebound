import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// `window.orientation` é antigo, mas só existe em celulares e tablets e tem o
/// mesmo sentido em todos eles: -90, 0, 90 ou 180.
int _ler() {
  final graus = web.window.getProperty<JSAny?>('orientation'.toJS);
  return graus.isA<JSNumber>() ? (graus as JSNumber).toDartInt % 360 : 0;
}

ValueListenable<int> criarAnguloDaTela() {
  final angulo = ValueNotifier(_ler());
  final aoVirar = ((web.Event _) => angulo.value = _ler()).toJS;
  // Cada navegador avisa em uma ordem, e a medida da tela pode chegar antes.
  web.window
    ..addEventListener('orientationchange', aoVirar)
    ..addEventListener('resize', aoVirar);
  return angulo;
}
