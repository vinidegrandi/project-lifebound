import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'arte_itens.dart';
import 'avatar.dart';
import 'avatar_arte.dart';
import 'equipamento.dart';
import 'golpes.dart';
import 'miniatura.dart';
import 'pecas.dart';
import 'progresso.dart';
import 'visual.dart';

/// Armas e roupas da classe do herói, numa vitrine. Tocar em um item o veste na
/// arena, acima, sem comprar: a pessoa pode provar peças de várias abas juntas.
/// O que ele faz e quanto custa aparecem uma vez só, embaixo da vitrine.
class PainelLoja extends StatefulWidget {
  const PainelLoja({
    super.key,
    required this.avatar,
    required this.progresso,
    required this.aoProvar,
    required this.aoVerEspecial,
    required this.aoComprar,
    required this.aoUsar,
    required this.aoVoltar,
  });

  /// Em telas altas, a vitrine cabe inteira, e o resto fica para a arena.
  static double altura(double tela) => min(462, max(372, tela * .6));

  /// O herói com o que está usando de verdade.
  final Avatar avatar;
  final Progresso progresso;

  /// Mostra o herói vestido em cena. Com `atacar`, também o golpe da arma.
  final void Function(Avatar avatar, {required bool atacar}) aoProvar;

  /// Mostra em cena o golpe especial da arma do herói.
  final ValueChanged<Avatar> aoVerEspecial;
  final ValueChanged<Item> aoComprar;
  final ValueChanged<Item> aoUsar;
  final VoidCallback aoVoltar;

  @override
  State<PainelLoja> createState() => _PainelLojaState();
}

class _PainelLojaState extends State<PainelLoja> {
  Vaga _vaga = Vaga.arma;
  late Equipamento _prova = widget.avatar.equipamento;

  /// Abre a vitrine na fileira do que está vestido.
  late ScrollController _rolagem = _rolar();

  /// As armas são 8, e as peças de cada lugar, 6: a última fileira fica cheia.
  int get _colunas => _vaga == Vaga.arma ? 4 : 3;

  ScrollController _rolar() {
    final onde = itensDaLoja(widget.avatar.classe, _vaga).indexOf(_escolhido);
    return ScrollController(
      initialScrollOffset: max(0, onde ~/ _colunas) * _Vitrine.passo,
    );
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  Item get _escolhido => _prova.em(_vaga);

  void _provar(Item item) {
    setState(() => _prova = _prova.com(item));
    final vestido = widget.avatar.vestindo(_prova);
    widget.aoProvar(
      // Quem prova um elmo quer vê-lo, mesmo que o esconda na luta.
      item.vaga == Vaga.cabeca ? vestido.com(cobreCabeca: true) : vestido,
      atacar: item is Arma,
    );
  }

  void _abrir(Vaga vaga) {
    if (vaga == _vaga) return;
    final antiga = _rolagem;
    setState(() {
      _vaga = vaga;
      _rolagem = _rolar();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => antiga.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final itens = itensDaLoja(widget.avatar.classe, _vaga);
    final item = _escolhido;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BotaoDeIcone(
              rotulo: 'Voltar',
              desenho: Desenhos.voltar,
              aoTocar: widget.aoVoltar,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LetraIgual(
                textos: Vaga.values.map((v) => v.nome),
                estilo: Letras.texto.copyWith(height: 1),
                colunas: Vaga.values.length,
                ocupado: 3 * umPixel,
                construir: (letra) => Row(
                  spacing: umPixel,
                  children: [
                    for (final v in Vaga.values)
                      Expanded(
                        child: _Aba(
                          vaga: v,
                          letra: letra,
                          aberta: v == _vaga,
                          aoTocar: () => _abrir(v),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Rolavel(
            child: ListView(
              key: ValueKey(_vaga),
              controller: _rolagem,
              padding: EdgeInsets.zero,
              children: [
                for (var i = 0; i < itens.length; i += _colunas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: _Vitrine.espaco),
                    child: Row(
                      spacing: _Vitrine.espaco,
                      children: [
                        for (final item in itens.skip(i).take(_colunas))
                          Expanded(
                            child: _Vitrine(
                              item: item,
                              avatar: widget.avatar,
                              provando: item == _escolhido,
                              usando:
                                  item == widget.avatar.equipamento.em(_vaga),
                              dela: widget.progresso.tem(item),
                              cabeNoBolso:
                                  item.preco <= widget.progresso.moedas,
                              aoTocar: () => _provar(item),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Altura fixa: o botão não pula ao passar de um item a outro.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 74),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Descricao(item),
              if (_vaga == Vaga.cabeca && !widget.avatar.cobreCabeca)
                Text(
                  'Você escolheu esconder esta peça na luta, mas ela vale '
                  'igual. Para mostrar, abra Meu herói.',
                  style: Letras.texto,
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 10,
          children: [
            if (item case final Arma arma)
              Expanded(
                flex: 4,
                child: _VerGolpe(
                  arma: arma,
                  aoTocar: () =>
                      widget.aoVerEspecial(widget.avatar.vestindo(_prova)),
                ),
              ),
            Expanded(flex: 5, child: _acao()),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _acao() {
    final item = _escolhido;
    final falta = item.preco - widget.progresso.moedas;
    if (item == widget.avatar.equipamento.em(_vaga)) {
      return const Botao(rotulo: 'Em uso', aoTocar: null);
    }
    if (widget.progresso.tem(item)) {
      return Botao(
        rotulo: 'Usar',
        principal: true,
        aoTocar: () => widget.aoUsar(item),
      );
    }
    if (falta > 0) {
      return Botao(
        rotulo: falta == 1 ? 'Falta 1 moeda' : 'Faltam $falta moedas',
        aoTocar: null,
      );
    }
    return Botao(
      rotulo: 'Comprar por ${item.preco}',
      principal: true,
      aoTocar: () => widget.aoComprar(item),
    );
  }
}

class _Aba extends StatelessWidget {
  const _Aba({
    required this.vaga,
    required this.letra,
    required this.aberta,
    required this.aoTocar,
  });

  final Vaga vaga;
  final TextStyle letra;
  final bool aberta;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = aberta ? Cores.osso : Cores.texto;
    return Ladrilho(
      rotulo: vaga.nome,
      marcado: aberta,
      aoTocar: aoTocar,
      padding: const EdgeInsets.fromLTRB(3, 7, 3, 5),
      child: SizedBox(
        height: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icone(switch (vaga) {
              Vaga.arma => Desenhos.espada,
              Vaga.cabeca => Desenhos.elmo,
              Vaga.torso => Desenhos.camisa,
              Vaga.pernas => Desenhos.calca,
              Vaga.pes => Desenhos.bota,
            }, cor: cor),
            Text(vaga.nome, maxLines: 1, style: letra.copyWith(color: cor)),
          ],
        ),
      ),
    );
  }
}

/// Um item na vitrine: o desenho, a raridade e o preço.
class _Vitrine extends StatelessWidget {
  const _Vitrine({
    required this.item,
    required this.avatar,
    required this.provando,
    required this.usando,
    required this.dela,
    required this.cabeNoBolso,
    required this.aoTocar,
  });

  static const espaco = 2 * umPixel;
  static const _figura = 76.0;
  static const _rodape = 26.0;

  /// De uma fileira ao começo da próxima.
  static const passo = _figura + _rodape + espaco;

  final Item item;
  final Avatar avatar;
  final bool provando, usando, dela, cabeNoBolso;
  final VoidCallback aoTocar;

  Widget _desenho() {
    if (item case final Arma arma) {
      return Recorte(
        () => desenharIcone(arma),
        chave: arma,
        recorte: Rect.fromLTWH(
          0,
          0,
          ladoDoIcone.toDouble(),
          ladoDoIcone.toDouble(),
        ),
      );
    }
    // Sempre no mesmo corpo, para as peças ficarem no lugar do recorte.
    final manequim = Avatar(
      classe: item.classe,
      sexo: avatar.sexo,
      pele: avatar.pele,
      cabelo: Cabelo.raspado,
      corDoCabelo: avatar.corDoCabelo,
      barba: false,
    ).vestindo(avatar.equipamento.com(item));
    return Recorte(
      () => desenharLuta(manequim, 0, soRoupa: true),
      chave: manequim,
      pontos: 3,
      recorte: switch (item.vaga) {
        Vaga.cabeca => const Rect.fromLTWH(37, 35, 30, 24),
        Vaga.torso => const Rect.fromLTWH(34, 56, 30, 24),
        Vaga.pernas => const Rect.fromLTWH(35, 69, 30, 24),
        _ => const Rect.fromLTWH(35, 71, 30, 24),
      },
    );
  }

  /// Traz para a vista um item que estava cortado pela borda da vitrine.
  void _tocar(BuildContext context) {
    aoTocar();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      for (final borda in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(
          context,
          duration: duracao(context, 200),
          alignmentPolicy: borda,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Ladrilho(
    rotulo:
        '${item.nome}, ${item.raridade.nome}, ${_poder(item)}, '
        '${usando
            ? 'Em uso'
            : dela
            ? 'Já é sua'
            : '${item.preco} moedas'}',
    marcado: provando,
    halo: _figura / 2,
    aoTocar: () => _tocar(context),
    child: Column(
      children: [
        SizedBox(
          height: _figura,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _desenho(),
              Positioned(
                left: 7,
                top: 7,
                child: Icone(
                  Desenhos.gema,
                  cor: Cores.daRaridade(item.raridade),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: _rodape,
          child: Align(
            alignment: const Alignment(0, -.4),
            child: usando
                ? Text(
                    'Em uso',
                    style: Letras.texto.copyWith(height: 1, color: Cores.osso),
                  )
                : dela
                ? Text(
                    'Sua',
                    style: Letras.texto.copyWith(height: 1, color: Cores.bom),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Moedas(
                      item.preco,
                      cor: cabeNoBolso
                          ? null
                          // Em cima da brasa, o cinza precisa de mais luz.
                          : provando
                          ? Cores.texto
                          : Cores.apagado,
                    ),
                  ),
          ),
        ),
      ],
    ),
  );
}

String _poder(Item item) => switch (item) {
  Arma(inicial: true) => 'Arma inicial',
  Arma(:final dano) => '+$dano% dano',
  Peca(inicial: true) => 'Roupa inicial, sem bônus',
  Peca(:final valor, :final atributo) =>
    '+$valor% ${atributo == Atributo.estamina ? 'vida' : atributo.nome}',
  _ => '',
};

/// O atributo que a peça sempre fortalece, e o que ele faz na luta.
(String, String) _paraQue(Peca peca) => switch (peca.atributo) {
  Atributo.forca => ('Força', 'aumenta o dano'),
  Atributo.destreza => ('Destreza', 'ataca mais vezes'),
  Atributo.inteligencia when peca.classe.usaMagia => (
    'Inteligência',
    'mais magia e críticos',
  ),
  Atributo.inteligencia => ('Inteligência', 'mais golpes críticos'),
  Atributo.estamina => ('Vida', 'aguenta mais golpes'),
};

/// O item que está sendo provado: nome, raridade, poder e o que ele faz.
class _Descricao extends StatelessWidget {
  const _Descricao(this.item);

  final Item item;

  @override
  Widget build(BuildContext context) {
    // O que o item faz, com a cor dele.
    final (String, Color, String)? efeito = switch (item) {
      Arma(:final condicao?) => (
        condicao.nome,
        Color(0xFF000000 | rampaDaCondicao(condicao)[2]),
        condicao.descricao,
      ),
      final Peca p => (_paraQue(p).$1, Cores.de(p.atributo), _paraQue(p).$2),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.nome, style: Letras.nome),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: item.raridade.nome,
                style: TextStyle(color: Cores.daRaridade(item.raridade)),
              ),
              TextSpan(text: '   ${_poder(item)}'),
            ],
          ),
          style: Letras.texto,
        ),
        if (efeito case (final nome, final cor, final oQueFaz))
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: nome,
                  style: TextStyle(color: cor),
                ),
                TextSpan(text: ': $oQueFaz'),
              ],
            ),
            style: Letras.texto,
          ),
      ],
    );
  }
}

/// Mostra o golpe especial da arma, com o nome dele.
class _VerGolpe extends StatelessWidget {
  const _VerGolpe({required this.arma, required this.aoTocar});

  final Arma arma;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: 'Ver ${nomeDoEspecial(arma)}',
    aoTocar: aoTocar,
    construir: (apertado) => SizedBox(
      height: Botao.altura,
      child: Tecla(
        face: const Color(0xFF423B5B),
        luz: const Color(0xFF655D83),
        sombra: Cores.contorno,
        apertado: apertado,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Text('Ver golpe', style: Letras.texto.copyWith(height: 1.05)),
                Text(
                  nomeDoEspecial(arma),
                  style: Letras.texto.copyWith(height: 1.05, color: Cores.osso),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
