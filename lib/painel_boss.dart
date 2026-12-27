import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'boss.dart';
import 'equipamento.dart';
import 'ficha.dart';
import 'figura.dart';
import 'pecas.dart';
import 'progresso.dart';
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

/// Em uma ou duas palavras, quando o próximo boss chega, e o que o leitor de
/// tela diz disso.
(String, String) prazoDoBoss(AgendaDoBoss agenda) {
  if (agenda.aberta != null) return ('Boss!', 'está esperando você');
  final proxima = agenda.proxima;
  if (proxima == null) return ('', '');
  if (!proxima.certa) return ('até dom', 'chega até domingo');
  final faltam = diasAte(agenda.hoje, proxima.inicio);
  return faltam == 1
      ? ('amanhã', 'chega amanhã')
      : ('$faltam dias', 'chega em $faltam dias');
}

/// O rosto do boss, no alto do refúgio. Só existe enquanto ele está esperando:
/// antes de chegar e depois da luta, ele fica no menu.
class BotaoDoBoss extends StatelessWidget {
  const BotaoDoBoss({super.key, required this.agenda, required this.aoTocar});

  final AgendaDoBoss agenda;
  final VoidCallback aoTocar;

  /// Em telas de densidade 3, cada pixel do rosto ocupa quatro. Em telas
  /// estreitas ele é menor, para não cobrir o cenário.
  static Size _rostoEm(double largura) =>
      const Size(56, 60) * (largura < 360 ? 1 : 4 / 3);

  @override
  Widget build(BuildContext context) {
    if (agenda.aberta == null) return const SizedBox.shrink();
    final rosto = _rostoEm(MediaQuery.sizeOf(context).width);
    final (legenda, leitura) = prazoDoBoss(agenda);
    return Apertavel(
      rotulo: 'Boss da semana: ${agenda.boss.nome}, $leitura',
      aoTocar: aoTocar,
      construir: (apertado) => Transform.translate(
        offset: Offset(0, apertado ? umPixel : 0),
        child: Container(
          decoration: const ShapeDecoration(
            shape: BordaPixel(),
            color: Cores.bronze,
          ),
          padding: const EdgeInsets.all(umPixel),
          child: Container(
            width: rosto.width,
            clipBehavior: Clip.hardEdge,
            decoration: const ShapeDecoration(
              shape: BordaPixel(),
              color: Color(0xFF6E2432),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/${agenda.boss.rosto}',
                  width: rosto.width,
                  height: rosto.height,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
                Container(
                  height: 25,
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: Cores.brasa,
                  child: Text(legenda, style: Letras.nome.copyWith(height: 1)),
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
    required this.pontosLivres,
    required this.lutando,
    required this.resultado,
    required this.aoDistribuir,
    required this.aoEnfrentar,
    required this.aoVestir,
    required this.aoVoltar,
  });

  static const altura = 388.0;

  /// Enquanto ele não chega, não há botão embaixo.
  static const alturaDaEspera = altura - Botao.altura;

  /// O que aparece durante a luta: só a frase do alto.
  static const alturaNaLuta = 82.0;

  final AgendaDoBoss agenda;
  final FichaDoBoss boss;
  final Ficha heroi;

  /// Os que a pessoa ainda não distribuiu.
  final int pontosLivres;
  final bool lutando;

  /// A luta desta visita, se já aconteceu.
  final Duelo? resultado;
  final VoidCallback aoDistribuir;
  final VoidCallback aoEnfrentar;
  final ValueChanged<Item> aoVestir;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (lutando)
        const Cabecalho.recado('Seu herói enfrenta o boss...', aoVoltar: null)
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
    // Só há uma tentativa: ninguém deve lutar sem saber que tem pontos parados.
    final parados = aberta != null && pontosLivres > 0;
    return [
      Cabecalho(
        lugar: boss.boss.titulo,
        volta: 'Voltar ao refúgio',
        aoVoltar: aoVoltar,
      ),
      const SizedBox(height: 10),
      Text(
        aberta != null
            ? agenda.salvo.teste
                  ? 'Na versão de teste, dá para enfrentar quantas vezes quiser.'
                  : '${_ate(aberta)} É uma tentativa só.'
            : proxima == null
            ? ''
            : proxima.certa
            ? 'Chega ${quandoChega(proxima, agenda.hoje)}. '
                  '${agenda.boss.dica}'
            : 'Chega ao fechar a semana, ou no domingo.',
        style: Letras.texto,
      ),
      if (_pecaNaVez(_progresso.vitoriasContra(boss.boss)) case final peca?
          when !agenda.salvo.teste)
        Text.rich(
          TextSpan(
            text: 'Se você vencer: ',
            children: [
              TextSpan(
                text: peca.nome,
                style: const TextStyle(color: Cores.osso),
              ),
            ],
          ),
          style: Letras.texto,
        ),
      const SizedBox(height: 8),
      _Comparacao(boss: boss, heroi: heroi),
      Expanded(
        child: _Cabe(
          Text(
            parados
                ? 'Você tem $pontosLivres ponto${s(pontosLivres)} '
                      'parado${s(pontosLivres)}. Distribua antes de lutar, para '
                      'chegar mais forte.'
                : colheita.atividades == 0
                ? 'Registre atividades para chegar mais forte.'
                : '${_jaLutou ? 'Desde o último boss' : 'Nesta semana'}: '
                      '${colheita.atividades} atividade'
                      '${s(colheita.atividades)}, '
                      '+${colheita.xp}\u00A0XP e '
                      '+${colheita.pontos}\u00A0ponto${s(colheita.pontos)}.',
            style: Letras.texto.copyWith(
              color: parados ? Cores.osso : Cores.bom,
            ),
          ),
          alinhamento: Alignment.centerLeft,
        ),
      ),
      if (aberta != null)
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Botao(
                rotulo: 'Enfrentar',
                desenho: Desenhos.espadas,
                principal: !parados,
                aoTocar: aoEnfrentar,
              ),
            ),
            if (parados)
              Expanded(
                child: Botao(
                  rotulo: 'Distribuir',
                  principal: true,
                  aoTocar: aoDistribuir,
                ),
              ),
          ],
        ),
      const SizedBox(height: 14),
    ];
  }

  Progresso get _progresso => agenda.salvo.progresso;

  bool get _jaLutou => _progresso.duelos.isNotEmpty;

  /// A peça da armadura que vem depois de tantas [vitorias] contra o boss. Nula
  /// se ela já está completa.
  Peca? _pecaNaVez(int vitorias) =>
      Peca.doBoss(resultado?.boss ?? boss.boss).elementAtOrNull(vitorias);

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
    final avatar = agenda.salvo.avatar ?? const Avatar();
    // Na versão de teste, todas já são da pessoa.
    final peca = d.venceu && !agenda.salvo.teste
        ? _pecaNaVez(_progresso.vitoriasContra(d.boss) - 1)
        : null;
    final vestir =
        peca != null &&
        _progresso.podeUsar(peca, avatar.classe) &&
        avatar.equipamento.em(peca.vaga) != peca;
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
                          '${primeira ? ' O troféu já está na sua sala.' : ''}'
                    : '${d.boss.nome} ficou com ${d.sobra}% da vida. '
                          'Você não perdeu nada do que ganhou.',
                textAlign: TextAlign.center,
                style: Letras.nome,
              ),
              if (peca != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    SizedBox(
                      width: 84,
                      child: FiguraDoItem(peca, avatar: avatar),
                    ),
                    Flexible(
                      child: Text(
                        '${peca.nome}\n'
                        'Peça ${Peca.doBoss(d.boss).indexOf(peca) + 1} de 4',
                        style: Letras.nome.copyWith(
                          color: Cores.daRaridade(peca.raridade),
                        ),
                      ),
                    ),
                  ],
                ),
              if (d.venceu)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Text(
                      '+',
                      style: Letras.titulo.copyWith(
                        height: 1,
                        color: Cores.ouroClaro,
                      ),
                    ),
                    Moedas(Boss.premio, tamanho: Letras.titulo.fontSize),
                  ],
                ),
              Text(
                agenda.salvo.teste
                    ? 'Na versão de teste, ele já está esperando de novo.'
                    : d.venceu
                    ? 'O próximo chega$volta, mais forte.'
                    : derrotas < 3
                    ? '$ela volta$volta, com a mesma força.'
                    : '$ela volta$volta, um pouco mais '
                          '${d.boss.feminino ? 'fraca' : 'fraco'}.',
                textAlign: TextAlign.center,
                style: Letras.texto,
              ),
            ],
          ),
        ),
      ),
      if (vestir)
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Botao(rotulo: 'Refúgio', aoTocar: aoVoltar),
            ),
            Expanded(
              child: Botao(
                rotulo: 'Vestir',
                principal: true,
                aoTocar: () => aoVestir(peca),
              ),
            ),
          ],
        )
      else
        Botao(rotulo: 'Voltar ao refúgio', principal: true, aoTocar: aoVoltar),
      const SizedBox(height: 14),
    ];
  }
}

/// Encolhe o conteúdo se, em telas estreitas, ele passar da altura que tem.
class _Cabe extends StatelessWidget {
  const _Cabe(this.child, {this.alinhamento = Alignment.center});

  final Widget child;
  final Alignment alinhamento;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, espaco) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alinhamento,
      child: SizedBox(width: espaco.maxWidth, child: child),
    ),
  );
}

/// Como a luta terminou.
class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {required this.cor});

  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Cabecalho.altura,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Semantics(
        header: true,
        child: Text(texto, style: Letras.titulo.copyWith(color: cor)),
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
    children: [
      const _Linha('', 'Você', 'Boss', titulo: true),
      for (final (nome, meu, dele) in [
        ('Nível', heroi.nivel, boss.nivel),
        ('Vida', heroi.vida, boss.vida),
        ('Dano', heroi.dano, boss.dano),
      ]) ...[const Separador(), _Linha(nome, '$meu', '$dele')],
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
        style: (titulo ? Letras.texto : Letras.nome).copyWith(
          height: 1,
          color: cor,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(nome, style: Letras.texto.copyWith(height: 1))),
          celula(meu, titulo ? Cores.texto : Cores.osso),
          celula(dele, titulo ? Cores.texto : Cores.perigo),
        ],
      ),
    );
  }
}
