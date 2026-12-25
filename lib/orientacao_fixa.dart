import 'package:flutter/foundation.dart';

/// Fora do navegador, o próprio sistema trava a tela em pé, em `main.dart`.
ValueListenable<int> criarAnguloDaTela() => ValueNotifier(0);
