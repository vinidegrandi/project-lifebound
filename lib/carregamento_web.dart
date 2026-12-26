import 'package:web/web.dart' as web;

void encerrarCarregamento() =>
    web.window.dispatchEvent(web.Event('jogo-pronto'));
