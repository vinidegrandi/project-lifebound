import 'package:material_ui/material_ui.dart';

import 'boss.dart';
import 'ficha.dart';
import 'rotina.dart';
import 'visual.dart';

/// Quando a [visita] começa, visto de [hoje]: 'amanhã', 'no sábado'.
String quandoChega(Visita visita, DateTime hoje) {
  final dia = visita.inicio.weekday;
  final faltam = diasAte(hoje, visita.inicio);
  if (faltam == 1) return 'amanhã';
  final nome =
      '${dia >= DateTime.saturday ? 'no' : 'na'} ${diasLongos[dia - 1]}';
  // De sete dias em diante, só o nome seria o da semana errada.
  return faltam < 7
      ? nome
      : '$nome, ${'${visita.inicio.day}'.padLeft(2, '0')}/'
            '${'${visita.inicio.month}'.padLeft(2, '0')}';
}

/// O rosto do boss, no alto do refúgio. Dourado quando ele está esperando.
class BotaoDoBoss extends StatelessWidget {
  const BotaoDoBoss({super.key, required this.agenda, required this.aoTocar});

  final AgendaDoBoss agenda;
  final VoidCallback aoTocar;

  /// Em telas de densidade 3, cada pixel do rosto ocupa quatro.
  static const _rosto = Size(56 * 4 / 3, 60 * 4 / 3);

  @override
  Widget build(BuildContext context) {
    final aberto = agenda.aberta != null;
    final proxima = agenda.proxima;
    final faltam = proxima == null ? 0 : diasAte(agenda.hoje, proxima.inicio);
    final (legenda, leitura) = aberto
        ? ('Boss!', 'está esperando você')
        : proxima == null
        ? ('Boss', '')
        : !proxima.certa
        ? ('até dom', 'chega até domingo')
        : faltam == 1
        ? ('amanhã', 'chega amanhã')
        : ('$faltam dias', 'chega em $faltam dias');
    final borda = aberto ? Cores.ouro : Cores.borda;
    return Apertavel(
      rotulo: 'Boss da semana: ${agenda.boss.nome}, $leitura',
      aoTocar: aoTocar,
      construir: (apertado) => Transform.translate(
        offset: Offset(0, apertado ? 3 : 0),
        child: Container(
          decoration: ShapeDecoration(shape: const BordaPixel(), color: borda),
          padding: const EdgeInsets.all(3),
          child: Container(
            width: _rosto.width,
            clipBehavior: Clip.hardEdge,
            decoration: ShapeDecoration(
              shape: const BordaPixel(),
              color: aberto ? const Color(0xFF6E2432) : Cores.painel,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/${agenda.boss.rosto}',
                  width: _rosto.width,
                  height: _rosto.height,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                  // Longe, ele ainda está na sombra.
                  color: aberto ? null : const Color(0x731D1830),
                  colorBlendMode: BlendMode.srcATop,
                ),
                Container(
                  height: 25,
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: aberto ? Cores.ouro : const Color(0xFF292340),
                  child: Text(
                    legenda,
                    style: TextStyle(
                      fontSize: aberto ? 25 : 20,
                      height: 1,
                      color: aberto ? Cores.tintaNoOuro : Cores.texto,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// O boss da semana: a força dele, quando chega e como foi a última luta.
class PainelBoss extends StatelessWidget {
  const PainelBoss({
    super.key,
    required this.agenda,
    required this.boss,
    required this.heroi,
    required this.lutando,
    required this.resultado,
    required this.aoEnfrentar,
    required this.aoVoltar,
  });

  static const altura = 344.0;

  /// O que aparece durante a luta: só a frase do alto.
  static const alturaNaLuta = 82.0;

  final AgendaDoBoss agenda;
  final FichaDoBoss boss;
  final Ficha heroi;
  final bool lutando;

  /// A luta desta visita, se já aconteceu.
  final Duelo? resultado;
  final VoidCallback aoEnfrentar;
  final VoidCallback aoVoltar;

  static const _texto = TextStyle(
    fontSize: 21,
    height: 1.12,
    color: Cores.texto,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (lutando)
        const SizedBox(
          height: 44,
          child: Center(
            child: Text(
              'Seu herói enfrenta o boss...',
              style: TextStyle(fontSize: 24, height: 1, color: Cores.osso),
            ),
          ),
        )
      else if (resultado case final duelo?)
        ..._depois(duelo)
      else
        ..._antes(),
    ],
  );

  List<Widget> _antes() {
    final aberta = agenda.aberta;
    final proxima = agenda.proxima;
    final colheita = agenda.colheita;
    String s(int n) => n == 1 ? '' : 's';
    return [
      _Titulo(boss.boss.nome),
      const SizedBox(height: 4),
      Text(
        aberta != null
            ? '${_ate(aberta)} É uma tentativa só.'
            : proxima == null
            ? ''
            : proxima.certa
            ? 'Chega ${quandoChega(proxima, agenda.hoje)}. '
                  'Até lá, fique mais forte.'
            : 'Chega ao fechar a semana, ou no domingo.',
        textAlign: TextAlign.center,
        style: _texto,
      ),
      const SizedBox(height: 10),
      _Comparacao(boss: boss, heroi: heroi),
      Expanded(
        child: _Cabe(
          Text(
            colheita.atividades == 0
                ? 'Registre atividades para chegar mais forte.'
                : '${_jaLutou ? 'Desde o último boss' : 'Nesta semana'}: '
                      '${colheita.atividades} atividade'
                      '${s(colheita.atividades)}, '
                      '+${colheita.xp}\u00A0XP e '
                      '+${colheita.pontos}\u00A0ponto${s(colheita.pontos)}.',
            textAlign: TextAlign.center,
            style: _texto.copyWith(color: Cores.bom),
          ),
        ),
      ),
      Row(
        spacing: 12,
        children: [
          if (aberta != null)
            SizedBox(
              width: 112,
              child: Botao(rotulo: 'Voltar', aoTocar: aoVoltar),
            ),
          Expanded(
            child: aberta == null
                ? Botao(rotulo: 'Voltar ao refúgio', aoTocar: aoVoltar)
                : Botao(
                    rotulo: 'Enfrentar',
                    desenho: Desenhos.espadas,
                    principal: true,
                    aoTocar: aoEnfrentar,
                  ),
          ),
        ],
      ),
      const SizedBox(height: 14),
    ];
  }

  bool get _jaLutou => agenda.salvo.progresso.duelos.isNotEmpty;

  String _ate(Visita v) => diasAte(agenda.hoje, v.fim) == 0
      ? 'Só até hoje.'
      : 'Fica até ${diasLongos[v.fim.weekday - 1]}.';

  List<Widget> _depois(Duelo d) {
    final proxima = agenda.proxima;
    final volta = proxima == null
        ? ''
        : proxima.certa
        ? ' ${quandoChega(proxima, agenda.hoje)}'
        : ' na semana que vem';
    final derrotas = agenda.salvo.progresso.duelos.reversed
        .takeWhile((d) => !d.venceu)
        .length;
    final primeira =
        d.venceu &&
        agenda.salvo.progresso.duelos
                .where((o) => o.venceu && o.boss == d.boss)
                .length ==
            1;
    final ela = d.boss.feminino ? 'Ela' : 'Ele';
    return [
      _Titulo(
        d.venceu ? 'Vitória!' : 'Desta vez não deu',
        cor: d.venceu ? Cores.ouroClaro : Cores.perigo,
      ),
      Expanded(
        child: _Cabe(
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Text(
                d.venceu
                    ? '${d.boss.nome} caiu!'
                          '${primeira ? ' O troféu já está no seu refúgio.' : ''}'
                    : '${d.boss.nome} ficou com ${d.sobra}% da vida. '
                          'Você não perdeu nada do que ganhou.',
                textAlign: TextAlign.center,
                style: _texto.copyWith(fontSize: 23, color: Cores.osso),
              ),
              if (d.venceu)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Text(
                      '+',
                      style: TextStyle(
                        fontSize: 30,
                        height: 1,
                        color: Cores.ouroClaro,
                      ),
                    ),
                    Moedas(Boss.premio, tamanho: 30),
                  ],
                ),
              Text(
                d.venceu
                    ? 'O próximo chega$volta, mais forte.'
                    : derrotas < 3
                    ? '$ela volta$volta, com a mesma força.'
                    : '$ela volta$volta, um pouco mais '
                          '${d.boss.feminino ? 'fraca' : 'fraco'}.',
                textAlign: TextAlign.center,
                style: _texto,
              ),
            ],
          ),
        ),
      ),
      Botao(rotulo: 'Voltar ao refúgio', aoTocar: aoVoltar),
      const SizedBox(height: 14),
    ];
  }
}

/// Encolhe o conteúdo se, em telas estreitas, ele passar da altura que tem.
class _Cabe extends StatelessWidget {
  const _Cabe(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, espaco) => FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(width: espaco.maxWidth, child: child),
    ),
  );
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {this.cor = Cores.ouroClaro});

  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 34,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Semantics(
        header: true,
        child: Text(texto, style: TextStyle(fontSize: 32, color: cor)),
      ),
    ),
  );
}

/// O herói e o boss lado a lado.
class _Comparacao extends StatelessWidget {
  const _Comparacao({required this.boss, required this.heroi});

  final FichaDoBoss boss;
  final Ficha heroi;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 4,
    children: [
      const _Linha('', 'Você', 'Boss', titulo: true),
      _Linha('Nível', '${heroi.nivel}', '${boss.nivel}'),
      _Linha('Vida', '${heroi.vida}', '${boss.vida}'),
      _Linha('Dano', '${heroi.dano}', '${boss.dano}'),
    ],
  );
}

class _Linha extends StatelessWidget {
  const _Linha(this.nome, this.meu, this.dele, {this.titulo = false});

  final String nome, meu, dele;
  final bool titulo;

  @override
  Widget build(BuildContext context) {
    Widget celula(String texto, Color cor) => SizedBox(
      width: 78,
      child: Text(
        texto,
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: titulo ? 20 : 24, height: 1, color: cor),
      ),
    );
    return Container(
      color: titulo ? null : Cores.cartao,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: titulo ? 0 : 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              nome,
              style: const TextStyle(
                fontSize: 21,
                height: 1,
                color: Cores.texto,
              ),
            ),
          ),
          celula(meu, titulo ? Cores.texto : Cores.osso),
          celula(dele, titulo ? Cores.texto : Cores.perigo),
        ],
      ),
    );
  }
}
