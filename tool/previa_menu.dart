import 'package:lifebound/main.dart';
import 'package:lifebound/rotina.dart';
import 'package:lifebound/visual.dart';
import 'package:material_ui/material_ui.dart';

import 'previa.dart';

/// O refúgio da versão final, com uma faixa no alto para ver os dois casos: com
/// o boss longe e com ele esperando. Trocar recomeça do mesmo ponto.
///
///     flutter build web --release -t tool/previa_menu.dart --dart-define=teste=true
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _Previa());
}

class _Previa extends StatefulWidget {
  const _Previa();

  @override
  State<_Previa> createState() => _PreviaState();
}

class _PreviaState extends State<_Previa> {
  bool _bossAqui = Uri.base.queryParameters['boss'] == 'aqui';

  @override
  Widget build(BuildContext context) {
    final agora = tempoDoJogo(DateTime.now());
    final jogo = progressoDaPrevia(agora, bossEm: _bossAqui ? 0 : 3);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTextStyle(
        style: const TextStyle(fontFamily: 'Jersey'),
        child: ColoredBox(
          color: Cores.contorno,
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    _opcao('Boss longe', !_bossAqui, false),
                    _opcao('Boss aqui', _bossAqui, true),
                  ],
                ),
              ),
              Expanded(
                child: ClipRect(
                  child: LifeboundApp(
                    key: ValueKey(_bossAqui),
                    salvo: jogo,
                    daOutraVersao: jogo.com(
                      progresso: jogo.progresso.paraTeste,
                    ),
                    comAbertura: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opcao(String nome, bool marcada, bool aqui) => Semantics(
    button: true,
    selected: marcada,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _bossAqui = aqui),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: const BordaPixel(),
          color: marcada ? Cores.brasa : Cores.painel,
        ),
        child: Text(
          nome,
          style: Letras.texto.copyWith(
            height: 1,
            color: marcada ? Cores.osso : Cores.apagado,
          ),
        ),
      ),
    ),
  );
}
