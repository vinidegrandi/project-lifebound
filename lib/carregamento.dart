/// Tira da frente a tela de carregamento, que fica em web/index.html. Fora da
/// web ela não existe.
library;

export 'carregamento_fora.dart'
    if (dart.library.js_interop) 'carregamento_web.dart';
