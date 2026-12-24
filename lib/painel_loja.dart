import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'arte_itens.dart';
import 'avatar.dart';
import 'avatar_arte.dart';
import 'equipamento.dart';
import 'golpes.dart';
import 'miniatura.dart';
import 'progresso.dart';
import 'som.dart';
import 'visual.dart';

const _pequeno = TextStyle(fontSize: 19, height: 1.1, color: Cores.texto);

/// Armas e roupas da classe do herói. Tocar em um item o veste na arena, acima,
/// sem comprar: a pessoa pode provar peças de várias abas juntas.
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

  static double altura(double tela) => min(540, max(372, tela * .6));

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

  /// Abre a lista perto do que está vestido.
  late ScrollController _rolagem = _rolar();

  ScrollController _rolar() {
    final onde = itensDaLoja(widget.avatar.classe, _vaga).indexOf(_escolhido);
    return ScrollController(
      initialScrollOffset: max(0, onde - 1) * _Cartao.altura,
    );
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  Item get _escolhido => _prova.em(_vaga);

  void _provar(Item item) {
    Som.jogo.tocar(Efeito.toque, volume: .4);
    setState(() => _prova = _prova.com(item));
    final vestido = widget.avatar.vestindo(_prova);
    widget.aoProvar(
      // Quem prova um elmo quer vê-lo, mesmo que o esconda na luta.
      item.vaga == Vaga.cabeca ? vestido.com(cobreCabeca: true) : vestido,
      atacar: item is Arma,
    );
  }

  void _abrir(Vaga vaga) {
    Som.jogo.tocar(Efeito.toque, volume: .4);
    if (vaga == _vaga) return;
    final antiga = _rolagem;
    setState(() {
      _vaga = vaga;
      _rolagem = _rolar();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => antiga.dispose());
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        spacing: 6,
        children: [
          for (final v in Vaga.values)
            Expanded(
              child: _Aba(
                vaga: v,
                aberta: v == _vaga,
                aoTocar: () => _abrir(v),
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
      if (_vaga == Vaga.cabeca && !widget.avatar.cobreCabeca)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Você escolheu esconder esta peça na luta, mas ela vale igual. '
            'Para mostrar, abra Meu herói.',
            style: TextStyle(fontSize: 19, height: 1.1, color: Cores.texto),
          ),
        ),
      Expanded(
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          child: ListView(
            key: ValueKey(_vaga),
            controller: _rolagem,
            padding: EdgeInsets.zero,
            children: [
              for (final item in itensDaLoja(widget.avatar.classe, _vaga))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Cartao(
                    item: item,
                    avatar: widget.avatar,
                    provando: item == _escolhido,
                    usando: item == widget.avatar.equipamento.em(_vaga),
                    dela: widget.progresso.tem(item),
                    aoTocar: () => _provar(item),
                    aoVerEspecial: () =>
                        widget.aoVerEspecial(widget.avatar.vestindo(_prova)),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        spacing: 14,
        children: [
          Expanded(
            flex: 2,
            child: Botao(rotulo: 'Voltar', aoTocar: widget.aoVoltar),
          ),
          Expanded(flex: 3, child: _acao()),
        ],
      ),
      const SizedBox(height: 14),
    ],
  );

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
      desenho: Desenhos.moeda,
      principal: true,
      aoTocar: () => widget.aoComprar(item),
    );
  }
}

class _Aba extends StatelessWidget {
  const _Aba({required this.vaga, required this.aberta, required this.aoTocar});

  final Vaga vaga;
  final bool aberta;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = aberta ? Cores.tintaNoOuro : Cores.osso;
    return Semantics(
      button: true,
      selected: aberta,
      label: vaga.nome,
      onTap: aoTocar,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: aoTocar,
        child: Container(
          height: 58,
          decoration: ShapeDecoration(
            shape: const BordaPixel(),
            color: aberta ? Cores.ouro : Cores.cartao,
          ),
          padding: const EdgeInsets.fromLTRB(3, 6, 3, 6),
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  vaga.nome,
                  style: TextStyle(fontSize: 19, height: 1, color: cor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao({
    required this.item,
    required this.avatar,
    required this.provando,
    required this.usando,
    required this.dela,
    required this.aoTocar,
    required this.aoVerEspecial,
  });

  final Item item;
  final Avatar avatar;

  /// Traz para a vista um cartão que estava cortado pela borda da lista.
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
          duration: const Duration(milliseconds: 200),
          alignmentPolicy: borda,
        );
      }
    });
  }

  final bool provando, usando, dela;
  final VoidCallback aoTocar, aoVerEspecial;

  /// Cada desenho ocupa o mesmo espaço, com pixels de tamanho inteiro.
  static const _lado = ladoDoIcone * 2.0;

  /// De um cartão ao começo do próximo, quando o texto não passa do desenho.
  static const altura = _lado + 24;

  Widget _desenho() {
    if (item case final Arma arma) {
      return Miniatura(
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
    return Miniatura(
      () => desenharLuta(manequim, 0, soRoupa: true),
      chave: manequim,
      recorte: switch (item.vaga) {
        Vaga.cabeca => const Rect.fromLTWH(39, 34, 26, 26),
        Vaga.torso => const Rect.fromLTWH(36, 55, 26, 26),
        Vaga.pernas => const Rect.fromLTWH(37, 68, 26, 26),
        _ => const Rect.fromLTWH(40, 74.5, 19.5, 19.5),
      },
    );
  }

  String get _poder => switch (item) {
    Arma(inicial: true, :final condicao?) => condicao.nome,
    Arma(inicial: true) => 'Arma inicial',
    Arma(:final dano, condicao: null) => '+$dano% dano',
    Arma(:final dano, :final condicao?) => '+$dano% dano, ${condicao.nome}',
    Peca(inicial: true) => 'Roupa inicial',
    Peca(:final vida) => '+$vida% vida',
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final cor = Cores.daRaridade(item.raridade);
    final estado = usando
        ? 'Em uso'
        : dela
        ? 'Já é sua'
        : null;
    final condicao = switch (item) {
      Arma(:final condicao?) => condicao,
      _ => null,
    };
    final cartao = Semantics(
      button: true,
      selected: provando,
      label:
          '${item.nome}, ${item.raridade.nome}, $_poder, '
          '${estado ?? '${item.preco} moedas'}',
      onTap: () => _tocar(context),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tocar(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
          child: Row(
            children: [
              Container(
                width: _lado,
                height: _lado,
                color: Cores.noite,
                child: _desenho(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nome,
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1,
                        color: Cores.osso,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: item.raridade.nome,
                            style: TextStyle(color: cor),
                          ),
                          TextSpan(
                            text: item.inicial
                                ? '  Inicial'
                                : '  ${_poder.split(', ').first}',
                          ),
                        ],
                      ),
                      style: _pequeno,
                    ),
                    // A explicação só aparece na arma que está sendo provada.
                    if (condicao != null)
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: condicao.nome,
                              style: TextStyle(
                                color: Color(
                                  0xFF000000 | rampaDaCondicao(condicao)[2],
                                ),
                              ),
                            ),
                            if (provando)
                              TextSpan(text: ': ${condicao.descricao}'),
                          ],
                        ),
                        style: _pequeno,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (estado == null)
                Moedas(item.preco)
              else
                Text(
                  estado,
                  style: _pequeno.copyWith(
                    color: usando ? Cores.ouroClaro : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: Cores.cartao,
        border: Border.all(
          color: provando ? Cores.ouro : Cores.cartao,
          width: 3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          cartao,
          if (item case final Arma arma when provando)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
              child: Botao(
                rotulo: 'Ver ${nomeDoEspecial(arma)}',
                desenho: Desenhos.espadas,
                aoTocar: aoVerEspecial,
              ),
            ),
        ],
      ),
    );
  }
}
