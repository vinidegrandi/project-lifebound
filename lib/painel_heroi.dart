import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'avatar_arte.dart';
import 'equipamento.dart';
import 'ficha.dart';
import 'miniatura.dart';
import 'pecas.dart';
import 'progresso.dart';
import 'visual.dart';

/// Criação do herói. Cada escolha aparece na hora na arena, acima do painel.
class PainelHeroi extends StatefulWidget {
  const PainelHeroi({
    super.key,
    required this.atual,
    required this.progresso,
    required this.aoMudar,
    required this.aoTerminar,
    required this.aoCancelar,
  });

  static double altura(double tela, EdgeInsets margem) =>
      max(300, (tela - margem.vertical) * .62);

  /// Herói que a pessoa está mudando, ou nulo na primeira vez.
  final Avatar? atual;

  /// Os pontos da pessoa, para mostrar como ela ficaria em cada classe.
  final Progresso progresso;

  /// Mostra o rascunho em cena. Com `atacar`, também o golpe da classe.
  final void Function(Avatar avatar, {required bool atacar}) aoMudar;
  final ValueChanged<Avatar> aoTerminar;
  final VoidCallback aoCancelar;

  @override
  State<PainelHeroi> createState() => _PainelHeroiState();
}

class _PainelHeroiState extends State<PainelHeroi> {
  static final _sorte = Random();

  late Avatar _v = widget.atual ?? const Avatar();

  void _mudar(Avatar v, {bool atacar = false}) {
    setState(() => _v = v);
    widget.aoMudar(v, atacar: atacar);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Cabecalho(
        lugar: widget.atual == null ? 'Crie seu herói' : 'Seu herói',
        temVolta: widget.atual != null,
        aoVoltar: widget.aoCancelar,
        lado: Botao.opcao(
          rotulo: 'Sortear',
          figura: const Icone(Desenhos.dado, cor: Cores.texto),
          aoTocar: () => _mudar(
            Avatar.sortear(_sorte)
                .com(armario: _v.armario, cobreCabeca: _v.cobreCabeca),
            atacar: true,
          ),
        ),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: Rolavel(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _opcoes(),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Botao(
        rotulo: 'Pronto',
        principal: true,
        aoTocar: () => widget.aoTerminar(_v),
      ),
      const SizedBox(height: 14),
    ],
  );

  List<Widget> _opcoes() => [
    LetraIgual(
      textos: Classe.values.map((c) => c.nome),
      estilo: Letras.texto.copyWith(height: 1),
      colunas: _colunasDasClasses,
      ocupado: 4 * umPixel,
      construir: (letra) => _Grade(colunas: _colunasDasClasses, [
        for (final c in Classe.values)
          Ladrilho(
            rotulo: c.nome,
            marcado: c == _v.classe,
            halo: 38,
            aoTocar: () => _mudar(_v.com(classe: c), atacar: true),
            padding: const EdgeInsets.only(top: umPixel, bottom: 7),
            child: Column(
              children: [
                // A arma não passa por cima da moldura.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: umPixel),
                  child: _busto(_v.com(classe: c)),
                ),
                const SizedBox(height: 3),
                Text(
                  c.nome,
                  maxLines: 1,
                  style: letra.copyWith(
                    color: c == _v.classe ? Cores.osso : null,
                  ),
                ),
              ],
            ),
          ),
      ]),
    ),
    const SizedBox(height: 10),
    Text('${_v.classe.descricao} ${_jeito(_v.classe)}', style: Letras.texto),
    const SizedBox(height: 10),
    _Valores(widget.progresso, _v),
    const SizedBox(height: 16),
    const Separador(),
    const SizedBox(height: 12),
    _linha(
      'Corpo',
      Sexo.values,
      (s) => s.nome,
      _v.sexo,
      (s) => _mudar(_v.com(sexo: s)),
    ),
    _linha(
      'Altura',
      Altura.values,
      (a) => a.nome,
      _v.altura,
      (a) => _mudar(_v.com(altura: a)),
    ),
    _linha(
      'Largura',
      Largura.values,
      (l) => l.nome,
      _v.largura,
      (l) => _mudar(_v.com(largura: l)),
    ),
    if (_v.sexo == Sexo.homem)
      _linha(
        'Barba',
        const [true, false],
        (b) => b ? 'Com barba' : 'Sem barba',
        _v.barba,
        (b) => _mudar(_v.com(barba: b)),
      ),
    ..._cores(
      'Pele',
      Pele.values,
      (p) => p.nome,
      (p) => p.rampa,
      _v.pele,
      (p) => _mudar(_v.com(pele: p)),
    ),
    _Titulo('Cabelo', detalhe: _v.cabelo.nome),
    _Grade([
      for (final c in Cabelo.values)
        Ladrilho(
          rotulo: c.nome,
          marcado: c == _v.cabelo,
          halo: 36,
          aoTocar: () => _mudar(_v.com(cabelo: c)),
          padding: const EdgeInsets.symmetric(vertical: umPixel),
          child: _rosto(_v.com(cabelo: c)),
        ),
    ]),
    if (_v.cabelo != Cabelo.careca || (_v.barba && _v.sexo == Sexo.homem))
      ..._cores(
        'Cor do cabelo',
        CorDoCabelo.values,
        (c) => c.nome,
        (c) => c.rampa,
        _v.corDoCabelo,
        (c) => _mudar(_v.com(corDoCabelo: c)),
      ),
    _Titulo('${_v.equipamento.em(Vaga.cabeca).nome} na luta'),
    Fileira(
      opcoes: const [true, false],
      nome: (b) => b ? 'Mostrar' : 'Esconder',
      atual: _v.cobreCabeca,
      aoEscolher: (b) => _mudar(_v.com(cobreCabeca: b)),
    ),
    const SizedBox(height: 8),
    Text(
      'Só muda a aparência. Escondida, a peça continua equipada e valendo.',
      style: Letras.texto,
    ),
    const SizedBox(height: 14),
  ];

  /// Duas fileiras de três: em uma só, os nomes ficariam miúdos.
  static const _colunasDasClasses = 3;

  /// Da cintura para cima, com o chapéu ou o elmo e a arma da classe.
  Widget _busto(Avatar v) => Recorte(
    () => desenharLuta(v.com(cobreCabeca: true), 0),
    chave: v.com(cobreCabeca: true),
    recorte: Rect.fromLTWH(
      24,
      (35 - (v.altura.escala - 1) * 55).roundToDouble(),
      54,
      30,
    ),
  );

  /// O rosto sem nada na cabeça: na arena, um elmo fechado o esconde.
  Widget _rosto(Avatar v) => Recorte(
    () => desenharRosto(v),
    chave: v,
    recorte: Rect.fromLTWH(
      41,
      (10 - (v.altura.escala - 1) * 24).roundToDouble(),
      30,
      34,
    ),
  );

  /// Pergunta e respostas na mesma linha.
  Widget _linha<T>(
    String titulo,
    List<T> opcoes,
    String Function(T) nome,
    T atual,
    ValueChanged<T> aoEscolher,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        SizedBox(
          width: 80,
          child: LetraIgual(
            textos: const ['Corpo', 'Altura', 'Largura', 'Barba'],
            estilo: Letras.nome,
            ocupado: 0,
            construir: (letra) => Text(titulo, maxLines: 1, style: letra),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Fileira(
            opcoes: opcoes,
            nome: nome,
            atual: atual,
            aoEscolher: aoEscolher,
          ),
        ),
      ],
    ),
  );

  List<Widget> _cores<T>(
    String titulo,
    List<T> opcoes,
    String Function(T) nome,
    List<int> Function(T) rampa,
    T atual,
    ValueChanged<T> aoEscolher,
  ) => [
    _Titulo(titulo, detalhe: nome(atual)),
    Row(
      spacing: 2 * umPixel,
      children: [
        for (final o in opcoes)
          Expanded(
            child: Apertavel(
              rotulo: '$titulo: ${nome(o)}',
              marcado: o == atual,
              volume: .4,
              aoTocar: () => aoEscolher(o),
              construir: (_) => Container(
                height: 44,
                decoration: ShapeDecoration(
                  shape: const BordaPixel(),
                  color: o == atual ? Cores.osso : Cores.painel,
                ),
                padding: const EdgeInsets.all(umPixel),
                child: Container(
                  decoration: ShapeDecoration(
                    shape: const BordaPixel(),
                    color: Cores.painel,
                  ),
                  padding: const EdgeInsets.all(umPixel),
                  child: ColoredBox(color: Color(0xFF000000 | rampa(o)[2])),
                ),
              ),
            ),
          ),
      ],
    ),
  ];
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {this.detalhe});

  final String texto;
  final String? detalhe;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: texto,
          children: [
            if (detalhe != null)
              TextSpan(text: '   $detalhe', style: Letras.texto),
          ],
        ),
        style: Letras.nome,
      ),
    ),
  );
}

/// Fileiras de cinco iguais. A última fica alinhada com as outras.
class _Grade extends StatelessWidget {
  const _Grade(this.filhos, {this.colunas = 5});

  static const _espaco = 2 * umPixel;

  final List<Widget> filhos;
  final int colunas;

  @override
  Widget build(BuildContext context) => Column(
    spacing: _espaco,
    children: [
      for (var i = 0; i < filhos.length; i += colunas)
        Row(
          spacing: _espaco,
          children: [
            for (var j = i; j < i + colunas; j++)
              Expanded(child: j < filhos.length ? filhos[j] : const SizedBox()),
          ],
        ),
    ],
  );
}

/// Toda classe usa qualquer arma, mas bate mais forte com as dela.
String _jeito(Classe classe) {
  final tipo = Equipamento.inicial(classe).arma.tipo;
  return 'Com ${tipo.plural.toLowerCase()}, bate ${tipo.jeito}% mais forte.';
}

/// O que o herói vale na luta com os pontos de hoje, para comparar as classes.
class _Valores extends StatelessWidget {
  const _Valores(this.progresso, this.avatar);

  final Progresso progresso;
  final Avatar avatar;

  @override
  Widget build(BuildContext context) {
    final fichas = {
      for (final c in Classe.values)
        c: Ficha.de(progresso, avatar.com(classe: c)),
    };
    final classe = avatar.classe;
    return Column(
      spacing: 2,
      children: [
        for (final (nome, atributo, quanto, sufixo) in [
          ('Vida', Atributo.estamina, (Ficha f) => f.vida, ''),
          (
            fichas[classe]!.causa == TipoDeDano.magico ? 'Magia' : 'Dano',
            fichas[classe]!.atributoDoDano,
            (Ficha f) => f.dano,
            '',
          ),
          ('Velocidade', Atributo.destreza, (Ficha f) => f.velocidade, ''),
          ('Crítico', Atributo.sorte, (Ficha f) => f.critico, '%'),
        ])
          _linha(
            nome,
            Cores.de(atributo),
            quanto(fichas[classe]!),
            fichas.values.map(quanto).reduce(max),
            sufixo,
            classe.bonus[atributo] ?? 0,
          ),
      ],
    );
  }

  Widget _linha(
    String nome,
    Color cor,
    int valor,
    int maior,
    String sufixo,
    int bonus,
  ) => MergeSemantics(
    child: Row(
      children: [
        SizedBox(width: 88, child: Text(nome, style: Letras.texto)),
        Expanded(
          child: Medidor(fracao: valor / maior, cor: cor),
        ),
        SizedBox(
          width: 62,
          child: Text(
            '$valor$sufixo',
            textAlign: TextAlign.right,
            style: Letras.texto.copyWith(color: Cores.osso),
          ),
        ),
        SizedBox(
          width: 54,
          child: Text(
            bonus == 0 ? '' : '${comSinal(bonus)}%',
            textAlign: TextAlign.right,
            style: Letras.texto.copyWith(
              color: bonus > 0 ? Cores.bom : Cores.perigo,
            ),
          ),
        ),
      ],
    ),
  );
}
