import 'dart:async';
import 'dart:math';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'arena.dart';
import 'avatar.dart';
import 'equipamento.dart';
import 'expedicao.dart';
import 'ficha.dart';
import 'lutador.dart';
import 'painel_expedicao.dart';
import 'pecas.dart';
import 'som.dart';
import 'visual.dart';

enum _Passo { entrada, portas, cena, bencaos, encontro, depois, fim }

/// A expedição do dia, da entrada da masmorra à volta para casa.
class TelaExpedicao extends StatefulWidget {
  const TelaExpedicao({
    super.key,
    required this.avatar,
    required this.ficha,
    required this.agenda,
    required this.agora,
    required this.som,
    required this.aoTocarSom,
    required this.rapido,
    required this.aoMudarPressa,
    required this.aoMudar,
    required this.aoLutar,
    required this.aoVoltar,
  });

  final Avatar avatar;
  final Ficha ficha;

  final AgendaDaExpedicao agenda;

  /// O dia do jogo.
  final DateTime Function() agora;
  final bool som;
  final VoidCallback aoTocarSom;

  /// Se as cenas passam em dobro.
  final bool rapido;
  final VoidCallback aoMudarPressa;

  /// Para salvar a cada passo.
  final ValueChanged<Jornada> aoMudar;
  final VoidCallback aoLutar;
  final VoidCallback aoVoltar;

  @override
  State<TelaExpedicao> createState() => _TelaExpedicaoState();
}

class _TelaExpedicaoState extends State<TelaExpedicao> {
  late Arena _arena = _novaArena();

  /// Antes de entrar, só empresta a vida para a barra.
  late Expedicao _e = switch (widget.agenda.emAndamento) {
    final j? => Expedicao.continuar(widget.ficha, j),
    null => _nova(),
  };
  var _passo = _Passo.entrada;
  int? _porta;

  /// O que a barra mostra. As regras já sabem o fim da luta; a tela, não.
  late int _vida = _e.vida;
  late int _moedas = _e.moedas;

  Evento? _evento;
  String _titulo = '';
  String _texto = '';

  Arena _novaArena() =>
      Arena(
          alturaPainel: PainelDasPortas.altura,
          avatar: widget.avatar,
          masmorra: true,
          // Ainda na porta, o herói está na sala anterior.
          funda: _funda(_e.salaFeita ? _e.sala : _e.sala - 1),
        )
        ..aoMudarVida = (vida) {
          if (mounted) setState(() => _vida = vida);
        };

  /// As salas depois do chefe são outras.
  static bool _funda(int sala) => sala > Expedicao.salaDoMeio;

  Expedicao _nova() {
    final agora = widget.agora();
    return Expedicao(
      widget.ficha,
      quando: agora,
      semente: agora.millisecondsSinceEpoch % 1000003,
      profundidade: widget.agenda.profundidade,
    );
  }

  /// O resultado de cada passo é salvo antes de a cena o mostrar: fechar o jogo
  /// no meio não perde nada nem dá outra tentativa.
  void _guardar() => widget.aoMudar(_e.jornada);

  void _mostrar(_Passo passo) => setState(() {
    _passo = passo;
    _vida = _e.vida;
    _moedas = _e.moedas;
  });

  void _cena(String titulo) => setState(() {
    _passo = _Passo.cena;
    _titulo = titulo;
  });

  void _contar(String titulo, String texto) {
    _titulo = titulo;
    _texto = texto;
    _mostrar(_Passo.depois);
  }

  void _seguirDe(_Passo passo) {
    if (_passo == passo) _seguir();
  }

  /// Depois do que aconteceu na sala: a bênção, a sala seguinte ou o fim.
  void _seguir() {
    if (_e.ofertas.isNotEmpty) return _mostrar(_Passo.bencaos);
    if (_e.noFim) return _mostrar(_Passo.fim);
    _e.avancar();
    _guardar();
    _porta = _e.noChefe ? 0 : null;
    _arena.heroi.pose(Pose.parado);
    _mostrar(_Passo.portas);
  }

  // Dois toques seguidos podem chegar antes de a tela mudar. Só vale o que é do
  // passo em que a expedição está.

  Future<void> _entrar() async {
    if (_passo != _Passo.portas) return;
    final arena = _arena;
    final indice = _porta!;
    final porta = _e.portas[indice];
    _cena(switch (porta) {
      PortaDeMonstro(:final monstro, :final nome) =>
        'Seu herói enfrenta ${monstro.feminino ? 'a' : 'o'} $nome.',
      _ => 'Seu herói atravessa a porta...',
    });
    await arena.passarPelaPorta(
      // A dos chefes é a do meio.
      _e.noChefe ? 1 : indice,
      funda: _funda(_e.sala),
      peca: switch (porta) {
        PortaDeMonstro() => null,
        PortaDaFogueira() => 'fogueira.png',
        PortaDeEvento(:final evento) => 'sala_${evento.name}.png',
      },
    );
    if (!mounted) return;
    switch (porta) {
      case final PortaDeMonstro p:
        final luta = _e.lutar(p);
        _guardar();
        await arena.lutar(luta, p.monstro, cores: coresDoPorte(p.porte));
        if (!mounted) return;
        if (_e.caiu) return _mostrar(_Passo.fim);
        await arena.mudarVida(_e.vida - luta.vidaNoFim);
        if (_e.noFim) {
          // O tesouro da masmorra.
          await arena.trocarPeca('sala_bau_aberto.png');
          await arena.chuvaDeMoedas(24);
        }
        if (mounted) _seguir();
      case PortaDaFogueira():
        final cura = _e.descansar();
        _guardar();
        await arena.mudarVida(cura);
        if (!mounted) return;
        _contar(
          'O fogo aquece seu herói',
          cura == 0
              ? 'A vida já estava cheia.'
              : 'Ele recuperou $cura de vida e está pronto para seguir.',
        );
      case PortaDeEvento(:final evento):
        _evento = evento;
        _mostrar(_Passo.encontro);
    }
  }

  void _escolherBencao(Bencao b) {
    if (_passo != _Passo.bencaos) return;
    Som.jogo.tocar(Efeito.nivel, volume: .5);
    _e.escolher(b);
    _guardar();
    _seguir();
  }

  Future<void> _abrirBau() async {
    if (_passo != _Passo.encontro) return;
    final arena = _arena;
    _cena('O baú range ao abrir...');
    final antes = _e.vida;
    final achou = _e.abrirBau();
    _guardar();
    Som.jogo.tocar(Efeito.madeira, velocidade: .7);
    await arena.espera(.7);
    await arena.trocarPeca('sala_bau_aberto.png');
    if (achou > 0) {
      await arena.chuvaDeMoedas(achou);
      if (mounted) _contar('Tesouro!', 'Havia $achou moedas no baú.');
    } else {
      await arena.mudarVida(_e.vida - antes);
      if (mounted) {
        _contar(
          'Era uma armadilha!',
          'Uma lâmina saltou do baú e tirou ${antes - _e.vida} de vida.',
        );
      }
    }
  }

  Future<void> _oferecerVida() async {
    if (_passo != _Passo.encontro) return;
    final antes = _e.vida;
    _cena('O altar aceita a oferta...');
    _e.oferecerVida();
    _guardar();
    await _arena.mudarVida(_e.vida - antes);
    if (mounted) _seguir();
  }

  Future<void> _comprarCura() async {
    if (_passo != _Passo.encontro) return;
    final antes = _e.vida;
    _cena('O mercador entrega um frasco morno...');
    _e.comprarCura();
    _guardar();
    await _arena.mudarVida(_e.vida - antes);
    if (mounted) _seguir();
  }

  void _comprarBencao() {
    if (_passo != _Passo.encontro) return;
    _e.comprarBencao();
    _guardar();
    _seguir();
  }

  /// Acende uma tocha, ou continua a expedição que ficou pela metade.
  void _comecar() {
    if (_passo != _Passo.entrada) return;
    // A tela ficou aberta até o dia virar.
    if (!widget.agenda.podeEntrar) return setState(() {});
    if (widget.agenda.emAndamento == null) {
      _e = _nova();
      _guardar();
    }
    _porta = _e.noChefe ? 0 : null;
    Som.jogo.tocar(Efeito.labareda, volume: .5);
    _e.salaFeita ? _seguir() : _mostrar(_Passo.portas);
  }

  void _sair() {
    if (_passo != _Passo.portas) return;
    // Sem ter entrado em nenhuma sala, a tocha continua acesa.
    if (_e.nadaFeito) return widget.aoVoltar();
    _e.irParaCasa();
    _guardar();
    _mostrar(_Passo.fim);
  }

  /// Com outra tocha guardada, dá para descer de novo sem passar pelo refúgio.
  void _deNovo() {
    if (_passo != _Passo.fim) return;
    _e = _nova();
    _arena = _novaArena();
    _passo = _Passo.entrada;
    _comecar();
  }

  /// As regras aparecem até a pessoa terminar a primeira expedição.
  bool get _primeiraVez =>
      !widget.agenda.progresso.jornadas.any((j) => j.fim != null);

  double _altura(double tela) => switch (_passo) {
    _Passo.entrada => _primeiraVez ? 376 : 256,
    _Passo.portas => PainelDasPortas.altura,
    _Passo.cena => 82,
    _Passo.bencaos => PainelDeOpcoes.altura(3, comBotao: false),
    _Passo.encontro => PainelDeOpcoes.altura(
      _opcoesDoEncontro().length,
      comBotao: true,
    ),
    _Passo.depois => PainelDeOpcoes.altura(0, comBotao: true) + 8,
    _Passo.fim => 330,
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) {
      final margem = MediaQuery.paddingOf(context);
      final altura = margem.bottom + _altura(espaco.maxHeight);
      _arena
        ..pressa = widget.rapido && _passo == _Passo.cena ? 2 : 1
        ..alturaPainel = min(altura, espaco.maxHeight * .7)
        ..alturaBarra = margem.top + BarraDaExpedicao.altura;
      return Stack(
        children: [
          Positioned.fill(
            child: ClipRect(
              key: ObjectKey(_arena),
              child: GameWidget(game: _arena),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BarraDaExpedicao(
                  sala: _passo == _Passo.entrada ? 0 : _e.sala,
                  profundidade: _e.profundidade,
                  moedas: _moedas,
                  vida: _vida,
                  vidaMaxima: _e.vidaMaxima,
                  som: widget.som,
                  aoTocarSom: widget.aoTocarSom,
                ),
                if (_e.bencaos.isNotEmpty && _passo != _Passo.fim)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 0, 0),
                    child: FileiraDeBencaos(expedicao: _e),
                  ),
              ],
            ),
          ),
          AnimatedPositioned(
            duration: duracao(context, 220),
            curve: Curves.easeOutCubic,
            left: 0,
            right: 0,
            bottom: 0,
            height: altura,
            child: Moldura(
              padding: EdgeInsets.fromLTRB(0, 12, 0, margem.bottom),
              // A margem fica dentro do corte, que não alcança o número no canto
              // de um botão.
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: altura - margem.bottom - 12 - Moldura.beirada,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _painel(),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _painel() => switch (_passo) {
    _Passo.entrada => _entrada(),
    _Passo.portas => PainelDasPortas(
      expedicao: _e,
      escolhida: _porta,
      aoEscolher: (i) => setState(() => _porta = i),
      aoEntrar: _entrar,
      aoSair: _sair,
    ),
    _Passo.cena => Cabecalho.recado(
      _titulo,
      temVolta: false,
      aoVoltar: null,
      lado: BotaoDaPressa(ligada: widget.rapido, aoTocar: widget.aoMudarPressa),
    ),
    _Passo.bencaos => PainelDeOpcoes(
      titulo: 'Escolha uma bênção',
      texto: Text('Ela vale até o fim desta expedição.', style: Letras.texto),
      opcoes: [
        for (final b in _e.ofertas)
          Opcao.bencao(b, aoTocar: () => _escolherBencao(b)),
      ],
    ),
    _Passo.encontro => PainelDeOpcoes(
      titulo: _evento!.nome,
      texto: Text(switch (_evento!) {
        Evento.bau =>
          'Em geral há moedas. Uma vez em cada três, é uma armadilha.',
        Evento.altar => 'O sangue no altar ainda está quente.',
        Evento.mercador => '"Pague com o que achou aqui dentro, viajante."',
      }, style: Letras.texto),
      opcoes: _opcoesDoEncontro(),
      botao: Botao(
        rotulo: 'Seguir adiante',
        aoTocar: () => _seguirDe(_Passo.encontro),
      ),
    ),
    _Passo.depois => PainelDeOpcoes(
      titulo: _titulo,
      texto: Text(_texto, style: Letras.texto),
      opcoes: const [],
      botao: Botao(
        rotulo: 'Seguir',
        principal: true,
        aoTocar: () => _seguirDe(_Passo.depois),
      ),
    ),
    _Passo.fim => _fim(),
  };

  List<Opcao> _opcoesDoEncontro() {
    const custo = Expedicao.custoEmVida;
    Opcao venda(
      String nome,
      String efeito,
      List<String> desenho,
      Color cor,
      int preco,
      VoidCallback aoTocar,
    ) => Opcao(
      nome: nome,
      efeito: efeito,
      desenho: desenho,
      cor: cor,
      lado: Moedas(preco),
      aoTocar: _e.moedas >= preco ? aoTocar : null,
    );
    return switch (_evento!) {
      Evento.bau => [
        Opcao(
          nome: 'Abrir o baú',
          efeito: 'A armadilha tiraria $custo% da vida',
          desenho: Desenhos.bolsa,
          cor: Cores.ouroClaro,
          aoTocar: _abrirBau,
        ),
      ],
      Evento.altar => [
        Opcao(
          nome: 'Oferecer sangue',
          efeito: _e.podeOferecerVida
              ? 'Perde $custo% da vida e ganha uma bênção'
              : 'Falta vida para a oferta',
          desenho: Desenhos.punhal,
          cor: Cores.perigo,
          aoTocar: _e.podeOferecerVida ? _oferecerVida : null,
        ),
      ],
      Evento.mercador => [
        venda(
          'Frasco morno',
          'Cura ${Expedicao.curaDaFogueira}% da vida',
          Desenhos.coracao,
          Cores.estamina,
          Expedicao.precoDaCura,
          _comprarCura,
        ),
        venda(
          'Pergaminho selado',
          'Uma bênção, entre três',
          Desenhos.pergaminho,
          Cores.inteligencia,
          Expedicao.precoDaBencao,
          _comprarBencao,
        ),
      ],
    };
  }

  static String _tochas(int n) => n == 1 ? 'tocha' : 'tochas';

  Widget _entrada() {
    final agenda = widget.agenda;
    final jornada = agenda.emAndamento;
    final n = agenda.tochas;
    final (titulo, explicacao) = switch (agenda) {
      _ when jornada != null => (
        'Expedição pela metade',
        jornada.sala == 1
            ? 'Seu herói está na primeira sala. A masmorra só espera até o fim '
                  'do dia.'
            : 'Seu herói está na sala ${jornada.sala}, com ${jornada.moedas} '
                  '${jornada.moedas == 1 ? 'moeda achada' : 'moedas achadas'}. '
                  'A masmorra só espera até o fim do dia.',
      ),
      _ when agenda.progresso.teste => (
        'Tochas infinitas',
        'Na versão de teste, entrar não gasta nenhuma. A masmorra está na '
            'profundidade ${_e.profundidade}.',
      ),
      _ when n == 0 => (
        'Falta uma tocha',
        'Cada atividade que você registra dá uma tocha. Sem ela, está escuro '
            'demais para entrar.',
      ),
      _ => (
        'Você tem $n ${_tochas(n)}',
        _e.profundidade == 1
            ? 'Entrar gasta uma. Cada atividade registrada dá mais uma, e dá '
                  'para guardar até ${AgendaDaExpedicao.maximoDeTochas}.'
            : 'Nesta profundidade, os monstros são '
                  '${Expedicao.porProfundidade * (_e.profundidade - 1)}% mais '
                  'fortes, e o Carcereiro paga '
                  '${min(_e.profundidade, Expedicao.maximoDoFundo) - 1} '
                  '${_e.profundidade == 2 ? 'moeda' : 'moedas'} a mais.',
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Cabecalho(lugar: 'A masmorra', aoVoltar: widget.aoVoltar),
        const SizedBox(height: 6),
        Expanded(
          child: Cabe(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                if (_primeiraVez)
                  for (final (desenho, cor, texto) in const [
                    (
                      Desenhos.lupa,
                      Cores.inteligencia,
                      'São dez salas, quase todas com três portas. O Condenado '
                          'guarda a quinta, e o Carcereiro, a última.',
                    ),
                    (
                      Desenhos.coracao,
                      Cores.estamina,
                      'A vida não volta entre as lutas, e aqui seu herói pode '
                          'cair.',
                    ),
                    (
                      Desenhos.bolsa,
                      Cores.ouroClaro,
                      'Vá para casa quando quiser. Se cair, perde metade das '
                          'moedas que achou.',
                    ),
                  ])
                    Row(
                      children: [
                        SizedBox(
                          width: 26,
                          child: Center(child: Icone(desenho, cor: cor)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(texto, style: Letras.texto)),
                      ],
                    ),
                const SizedBox.shrink(),
                Row(
                  children: [
                    Expanded(child: Text(titulo, style: Letras.nome)),
                    const SizedBox(width: 10),
                    for (var i = 0; i < AgendaDaExpedicao.maximoDeTochas; i++)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Icone(
                          Desenhos.chama,
                          cor: i < n ? Cores.bronze : Cores.borda,
                        ),
                      ),
                  ],
                ),
                Text(explicacao, style: Letras.texto),
              ],
            ),
            alinhamento: Alignment.topLeft,
          ),
        ),
        const SizedBox(height: 10),
        if (agenda.podeEntrar)
          Botao(
            rotulo: jornada == null ? 'Entrar' : 'Continuar',
            desenho: Desenhos.chama,
            principal: true,
            aoTocar: _comecar,
          )
        else
          Botao(
            rotulo: 'Lutar',
            desenho: Desenhos.espadas,
            principal: true,
            aoTocar: widget.aoLutar,
          ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _fim() {
    final venceu = _e.venceu;
    final levou = _e.moedasLevadas;
    return Column(
      children: [
        SizedBox(
          height: Cabecalho.altura,
          child: Center(
            child: Semantics(
              header: true,
              child: Text(
                _e.caiu
                    ? 'Seu herói caiu'
                    : venceu
                    ? 'Masmorra vencida!'
                    : 'De volta para casa',
                style: Letras.titulo.copyWith(
                  color: _e.caiu
                      ? Cores.perigo
                      : venceu
                      ? Cores.ouroClaro
                      : null,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Cabe(
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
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
                    Moedas(levou, tamanho: Letras.titulo.fontSize),
                    if (venceu) ...[
                      Text(
                        '  +',
                        style: Letras.titulo.copyWith(
                          height: 1,
                          color: Cores.osso,
                        ),
                      ),
                      Chaves(1, tamanho: Letras.titulo.fontSize),
                    ],
                  ],
                ),
                Text(
                  _e.caiu
                      ? switch (_e.moedas) {
                          0 =>
                            'Ele caiu na sala ${_e.sala}, sem nenhuma moeda.',
                          1 =>
                            'Ele caiu na sala ${_e.sala} e perdeu a moeda que achou.',
                          final n =>
                            'Ele caiu na sala ${_e.sala}. Achou $n moedas e '
                                'trouxe $levou.',
                        }
                      : venceu
                      ? 'Você passou pelas dez salas com $_vida de vida.'
                      : 'Você parou na porta da sala ${_e.sala} e ficou com '
                            'tudo o que achou.',
                  textAlign: TextAlign.center,
                  style: Letras.nome,
                ),
                Text(
                  [
                    if (_e.caiu)
                      'XP, nível, itens e as moedas de antes não mudam.',
                    if (venceu && !widget.agenda.progresso.teste)
                      switch (widget.agenda.progresso.chaves) {
                        final n when n < Arma.chaves =>
                          'O Carcereiro deixou uma chave. Com ${Arma.chaves}, '
                              'você abre uma das armas dele: já tem $n.',
                        final n =>
                          'Você tem $n chaves: troque ${Arma.chaves} por uma '
                              'arma do Carcereiro, na loja.',
                      },
                    // A jornada que acabou de terminar já conta na agenda.
                    if (widget.agenda.profundidade != _e.profundidade)
                      'Da próxima vez, a masmorra estará '
                          '${_e.caiu ? 'mais rasa' : 'mais funda'}: '
                          'profundidade ${widget.agenda.profundidade}.',
                  ].join(' '),
                  textAlign: TextAlign.center,
                  style: Letras.texto,
                ),
              ],
            ),
          ),
        ),
        if (widget.agenda.tochas case final n when n > 0)
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Botao(rotulo: 'Refúgio', aoTocar: widget.aoVoltar),
              ),
              Expanded(
                child: Botao(
                  rotulo: 'De novo',
                  desenho: Desenhos.chama,
                  principal: true,
                  selo: widget.agenda.progresso.teste ? 0 : n,
                  descricaoDoSelo: _tochas(n),
                  aoTocar: _deNovo,
                ),
              ),
            ],
          )
        else
          Botao(
            rotulo: 'Voltar ao refúgio',
            principal: true,
            aoTocar: widget.aoVoltar,
          ),
        const SizedBox(height: 14),
      ],
    );
  }
}
