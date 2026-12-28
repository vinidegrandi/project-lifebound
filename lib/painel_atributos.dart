import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'equipamento.dart';
import 'ficha.dart';
import 'pecas.dart';
import 'progresso.dart';
import 'visual.dart';

/// Distribui os pontos livres. Nada é gasto antes de confirmar.
class PainelAtributos extends StatefulWidget {
  const PainelAtributos({
    super.key,
    required this.progresso,
    required this.avatar,
    required this.aoConfirmar,
    required this.aoVoltar,
  });

  static const altura = 484.0;

  final Progresso progresso;

  /// De onde saem o bônus da classe e o equipamento.
  final Avatar avatar;
  final ValueChanged<Map<Atributo, int>> aoConfirmar;
  final VoidCallback aoVoltar;

  @override
  State<PainelAtributos> createState() => _PainelAtributosState();
}

class _PainelAtributosState extends State<PainelAtributos> {
  final _rascunho = {for (final a in Atributo.values) a: 0};

  /// Na versão de teste também dá para tirar os pontos já confirmados.
  int _daParaTirar(Atributo a) =>
      _rascunho[a]! +
      (widget.progresso.teste ? widget.progresso.distribuidos[a] ?? 0 : 0);

  /// Quantos pontos cada toque move. No teste, para um nível alto não levar
  /// centenas de toques.
  int get _passo =>
      widget.progresso.teste && widget.progresso.nivel > 20 ? 5 : 1;

  int get _gastos => _rascunho.values.fold(0, (soma, n) => soma + n);

  int get _restam => widget.progresso.pontosLivres - _gastos;

  /// O limite é conferido aqui, e não só ao desenhar: com o botão seguro, dois
  /// toques podem cair no mesmo quadro.
  void _por(Atributo a) =>
      setState(() => _rascunho[a] = _rascunho[a]! + min(_passo, _restam));

  void _tirar(Atributo a) => setState(
    () => _rascunho[a] = _rascunho[a]! - min(_passo, _daParaTirar(a)),
  );

  @override
  Widget build(BuildContext context) {
    final restam = _restam;
    final mudou = _rascunho.values.any((n) => n != 0);
    final antes = Ficha.de(widget.progresso, widget.avatar);
    final ficha = Ficha.de(widget.progresso, widget.avatar, mais: _rascunho);
    return Column(
      children: [
        Cabecalho(
          lugar: 'Atributos',
          aoVoltar: widget.aoVoltar,
          lado: restam == 0 && !mudou
              ? null
              : Text(
                  restam == 1 ? '1 ponto livre' : '$restam pontos livres',
                  style: Letras.texto.copyWith(
                    color: restam > 0 ? Cores.ouroClaro : null,
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LetraIgual(
            textos: Atributo.values.map(_nome),
            estilo: Letras.nome,
            ocupado: _Linha.ocupado,
            construir: (letraDoNome) => LetraIgual(
              textos: Atributo.values.map(
                (a) => _texto(a, _efeitos(a, antes, ficha), ficha),
              ),
              estilo: Letras.texto,
              ocupado: _Linha.ocupado,
              construir: (letraDoEfeito) => Column(
                children: [
                  for (final (i, a) in Atributo.values.indexed) ...[
                    if (i > 0) const Separador(),
                    Expanded(
                      child: _Linha(
                        atributo: a,
                        efeitos: _efeitos(a, antes, ficha),
                        letraDoNome: letraDoNome,
                        letraDoEfeito: letraDoEfeito,
                        ficha: ficha,
                        mudou: _rascunho[a] != 0,
                        aoTirar: _daParaTirar(a) > 0 ? () => _tirar(a) : null,
                        aoPor: restam > 0 ? () => _por(a) : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'As porcentagens são o bônus de '
            '${widget.avatar.classe.nome.toLowerCase()}.',
            style: Letras.texto,
          ),
        ),
        const SizedBox(height: 8),
        Botao(
          // Sem pontos, o próprio botão diz como ganhar mais.
          rotulo: restam == 0 && !mudou
              ? 'Suba de nível para ganhar pontos'
              : 'Confirmar',
          principal: true,
          aoTocar: mudou ? () => widget.aoConfirmar(_rascunho) : null,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

String _nome(Atributo a) => switch (a) {
  Atributo.forca => 'Força',
  Atributo.destreza => 'Destreza',
  Atributo.inteligencia => 'Inteligência',
  Atributo.estamina => 'Estamina',
  Atributo.sorte => 'Sorte',
};

/// Um número da luta, o que ele muda com os pontos do rascunho e a unidade.
typedef _Efeito = ({String nome, int era, int vale, String unidade});

/// O que o atributo faz pela classe do herói.
List<_Efeito> _efeitos(Atributo a, Ficha antes, Ficha ficha) {
  return [
    if (a == ficha.atributoDoDano)
      (
        nome: ficha.causa == TipoDeDano.magico ? 'Dano mágico' : 'Dano',
        era: antes.dano,
        vale: ficha.dano,
        unidade: '',
      ),
    ...switch (a) {
      Atributo.forca || Atributo.inteligencia => const [],
      Atributo.destreza => [
        (
          nome: 'Velocidade',
          era: antes.velocidade,
          vale: ficha.velocidade,
          unidade: '',
        ),
      ],
      Atributo.sorte => [
        (
          nome: 'Crítico',
          era: antes.critico,
          vale: ficha.critico,
          unidade: '%',
        ),
      ],
      Atributo.estamina => [
        (nome: 'Vida', era: antes.vida, vale: ficha.vida, unidade: ''),
      ],
    },
  ];
}

/// Os mesmos efeitos em texto corrido, para medir.
String _texto(Atributo a, List<_Efeito> efeitos, Ficha ficha) => efeitos.isEmpty
    ? _semEfeito(a, ficha)
    : [
        for (final e in efeitos)
          '${e.nome} ${e.vale}${e.unidade}'
              '${e.vale > e.era ? ' +${e.vale - e.era}' : ''}',
      ].join('  ');

/// Por que a força ou a inteligência não muda nada com a arma de agora. Na arma
/// mágica que aceita as duas, vale a maior.
String _semEfeito(Atributo a, Ficha ficha) =>
    ficha.equipamento!.arma.atributosDoDano.contains(a)
    ? 'Sua ${_nome(ficha.atributoDoDano).toLowerCase()} vale mais'
    : a == Atributo.forca
    ? 'Não muda o cajado'
    : 'Só com arma mágica';

/// Um atributo: o que ele muda na luta, os pontos e o bônus da classe.
class _Linha extends StatelessWidget {
  const _Linha({
    required this.atributo,
    required this.efeitos,
    required this.letraDoNome,
    required this.letraDoEfeito,
    required this.ficha,
    required this.mudou,
    required this.aoTirar,
    required this.aoPor,
  });

  static const _icone = 40.0;
  static const _pontos = 54.0;

  /// O que sobra da largura é do texto.
  static const ocupado = _icone + _pontos + 2 * BotaoDeIcone.lado + 8;

  final Atributo atributo;
  final List<_Efeito> efeitos;
  final TextStyle letraDoNome;
  final TextStyle letraDoEfeito;
  final Ficha ficha;
  final bool mudou;
  final VoidCallback? aoTirar;
  final VoidCallback? aoPor;

  @override
  Widget build(BuildContext context) {
    final nome = _nome(atributo);
    final bonus = ficha.classe!.bonus[atributo] ?? 0;
    return Row(
      children: [
        SizedBox(
          width: _icone,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Icone(switch (atributo) {
              Atributo.forca => Desenhos.halter,
              Atributo.destreza => Desenhos.pena,
              Atributo.inteligencia => Desenhos.livro,
              Atributo.estamina => Desenhos.coracao,
              Atributo.sorte => Desenhos.trevo,
            }, cor: Cores.de(atributo)),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nome, maxLines: 1, style: letraDoNome),
              Text.rich(
                TextSpan(
                  children: [
                    if (efeitos.isEmpty)
                      TextSpan(text: _semEfeito(atributo, ficha)),
                    for (final (i, e) in efeitos.indexed) ...[
                      TextSpan(text: '${i > 0 ? '  ' : ''}${e.nome} '),
                      TextSpan(
                        text: '${e.vale}${e.unidade}',
                        style: const TextStyle(color: Cores.osso),
                      ),
                      if (e.vale > e.era)
                        TextSpan(
                          text: ' +${e.vale - e.era}',
                          style: const TextStyle(color: Cores.bom),
                        ),
                    ],
                  ],
                ),
                maxLines: 1,
                style: letraDoEfeito,
              ),
            ],
          ),
        ),
        BotaoDeIcone(
          rotulo: 'Tirar ponto de $nome',
          desenho: Desenhos.menos,
          velocidade: .9,
          repete: true,
          aoTocar: aoTirar,
        ),
        SizedBox(
          width: _pontos,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Cabe(
                Text(
                  '${ficha.pontos[atributo]}',
                  style: Letras.titulo.copyWith(
                    height: 1,
                    color: mudou ? Cores.ouroClaro : null,
                  ),
                ),
              ),
              if (bonus != 0)
                _Cabe(
                  Text(
                    '${comSinal(bonus)}%',
                    style: Letras.texto.copyWith(
                      height: 1,
                      color: bonus > 0 ? Cores.bom : Cores.perigo,
                    ),
                  ),
                ),
            ],
          ),
        ),
        BotaoDeIcone(
          rotulo: 'Pôr ponto em $nome',
          desenho: Desenhos.mais,
          velocidade: 1.2,
          repete: true,
          aoTocar: aoPor,
        ),
      ],
    );
  }
}

/// Encolhe o texto nas telas estreitas, em vez de cortar.
class _Cabe extends StatelessWidget {
  const _Cabe(this.texto);

  final Widget texto;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: texto,
  );
}
