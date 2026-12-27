import 'dart:async';
import 'dart:math';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'arena.dart';
import 'atividades.dart';
import 'avatar.dart';
import 'boss.dart';
import 'carregamento.dart';
import 'cena.dart';
import 'formulario.dart';
import 'equipamento.dart';
import 'expedicao.dart';
import 'ficha.dart';
import 'luta.dart';
import 'painel_ajustes.dart';
import 'painel_atributos.dart';
import 'painel_boss.dart';
import 'painel_expedicao.dart';
import 'painel_heroi.dart';
import 'painel_loja.dart';
import 'painel_lutar.dart';
import 'painel_menu.dart';
import 'painel_nivel.dart';
import 'painel_refugios.dart';
import 'painel_santuario.dart';
import 'pecas.dart';
import 'progresso.dart';
import 'refugios.dart';
import 'rotina.dart';
import 'santuario.dart';
import 'som.dart';
import 'tela_expedicao.dart';
import 'tela_inicial.dart';
import 'tela_trofeus.dart';
import 'versao.dart';
import 'visual.dart';

enum _Lugar {
  formulario,
  heroi,
  santuario,
  menu,
  atributos,
  ajustes,
  loja,
  lutar,
  boss,
  expedicao,
  trofeus,
  refugios,
}

/// Entre a beirada do painel e o conteúdo.
const _respiro = 12.0;

/// O santuário é o ponto de partida; a luta, os atributos e a rotina se abrem a
/// partir dele. Quem ainda não tem rotina passa primeiro pelo formulário.
class Jogo extends StatefulWidget {
  const Jogo({
    super.key,
    required this.salvo,
    this.daOutraVersao,
    this.comAbertura = true,
  });

  final Salvo salvo;

  /// O jogo da versão que não está aberta, a final ou a de teste. Nulo para
  /// buscar o que está salvo, na hora de trocar.
  final Salvo? daOutraVersao;

  /// Falso para abrir direto no refúgio. Só as prévias usam.
  final bool comAbertura;

  @override
  State<Jogo> createState() => _JogoState();
}

class _JogoState extends State<Jogo> with WidgetsBindingObserver {
  late Salvo _salvo = _semExpedicaoAntiga(widget.salvo);

  /// O que a barra mostra. Só alcança o salvo quando o monstro cai.
  late Progresso _visivel = _salvo.progresso;
  late _Lugar _lugar = _salvo.rotina == null
      ? _Lugar.formulario
      : _salvo.avatar == null
      ? _Lugar.heroi
      : _Lugar.santuario;

  /// A tela inicial está na frente, com um cenário só dela. O refúgio carrega
  /// atrás e espera parado, para já estar pronto no toque.
  late bool _naAbertura = widget.comAbertura;
  final _abertura = Abertura();
  late Cena _cena = _refugio(TelaInicial.alturaDoConvite);
  int _passoDoFormulario = 0;

  /// O que está aberto veio do menu, e a seta volta para lá.
  bool _doMenu = false;
  late Salvo? _daOutraVersao = widget.daOutraVersao;

  /// A ordem da lista de lutas, que não muda enquanto ela está aberta, e a
  /// rotina de onde ela saiu.
  List<Tarefa> _tarefas = const [];
  Rotina? _rotinaDaLista;
  bool _lutando = false;

  /// A luta contra o boss que acabou de acontecer.
  Duelo? _duelo;

  /// A loja desce para o golpe especial aparecer na tela toda.
  bool _mostrandoGolpe = false;

  /// O nível que a última luta deu, até a pessoa ver o que ganhou.
  ({Ficha antes, Ficha depois, Refugio? refugio})? _subida;
  String? _mensagem;

  /// A atividade da luta que acabou de ser vencida.
  Tarefa? _vencida;
  bool _eraRaro = false;

  /// De onde se abriram os atributos, se não foi do menu.
  _Lugar? _voltaDosAtributos;

  /// O dia que as telas mostram, e quem avisa que ele virou.
  late DateTime _dia = _agora;
  Timer? _virada;

  Santuario _refugio(double alturaPainel) => Santuario(
    alturaPainel: alturaPainel,
    refugio: _salvo.refugio,
    avatar: _avatar,
  );

  /// Até a pessoa criar o próprio herói, vale o cavaleiro padrão.
  Avatar get _avatar => _salvo.avatar ?? const Avatar();

  /// O dia do jogo, que vira às 4h. Todas as regras usam este, e só o cenário
  /// segue o relógio do celular.
  DateTime get _agora =>
      tempoDoJogo(DateTime.now(), pulados: _salvo.diasPulados);

  Rotina get _rotina => _salvo.rotinaEm(_agora)!;

  /// Respostas novas que ainda não estão valendo.
  Troca? get _trocaMarcada => switch (_salvo.troca) {
    final troca? when _agora.isBefore(troca.inicio) => troca,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _esperarVirada();
    Som.jogo
      ..ligar(_salvo.som)
      ..preparar()
      ..trilha(Trilha.refugio);
    WidgetsBinding.instance.addPostFrameCallback((_) => _mostrarAbertura());
    final refugio = _cena;
    refugio.loaded.then((_) {
      if (_naAbertura) refugio.pauseEngine();
    });
  }

  /// O carregamento só sai da frente com a logo e o cenário já desenhados.
  Future<void> _mostrarAbertura() async {
    await Future.wait([precacheImage(Logo.imagem, context), _abertura.loaded])
        .timeout(const Duration(seconds: 5), onTimeout: () => const []);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => encerrarCarregamento())
      ..scheduleFrame();
  }

  void _comecar() {
    if (!_naAbertura) return;
    if (!_abertura.calma) {
      for (var i = 0; i < 24; i++) {
        _abertura.fogueira.soltarBrasa(altura: 44);
      }
    }
    _cena.resumeEngine();
    setState(() {
      _naAbertura = false;
      if (_lugar == _Lugar.heroi) {
        _cena = Arena(alturaPainel: _cena.alturaPainel, avatar: _avatar);
      }
    });
    if (_lugar == _Lugar.santuario && _salvo.nome == null) {
      unawaited(_nomear());
    }
    if (widget.salvo.recuperado) unawaited(_avisarDaCopia());
  }

  @override
  void dispose() {
    _virada?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Ao reabrir no dia seguinte, o botão precisa ser liberado.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _conferirDia();
    _esperarVirada();
  }

  void _esperarVirada() {
    final relogio = DateTime.now();
    var quando = DateTime(
      relogio.year,
      relogio.month,
      relogio.day,
      viradaDoDia,
    );
    if (!quando.isAfter(relogio)) {
      quando = DateTime(quando.year, quando.month, quando.day + 1, viradaDoDia);
    }
    _virada?.cancel();
    _virada = Timer(
      quando.difference(relogio) + const Duration(seconds: 1),
      () {
        _conferirDia();
        _esperarVirada();
      },
    );
  }

  /// O dia pode virar com qualquer tela aberta. A lista de lutas é refeita, com
  /// o que abre hoje.
  void _conferirDia() {
    final agora = _agora;
    final virou = diasAte(_dia, agora) != 0;
    setState(() => _dia = agora);
    if (_lugar != _Lugar.expedicao) _encerrarExpedicaoAntiga();
    if (virou && _lugar == _Lugar.lutar && !_lutando && _subida == null) {
      _irLutar();
    }
  }

  /// A expedição que ficou pela metade em outro dia já acabou: o herói voltou
  /// para casa com o que tinha achado.
  static Salvo _semExpedicaoAntiga(Salvo s) => s.com(
    progresso: s.progresso.semJornadaAntiga(
      tempoDoJogo(DateTime.now(), pulados: s.diasPulados),
    ),
  );

  void _encerrarExpedicaoAntiga() {
    if (!_salvo.progresso.jornadas.any((j) => j.fim == null)) return;
    final novo = _semExpedicaoAntiga(_salvo);
    _visivel = novo.progresso;
    _guardar(novo);
  }

  AgendaDaExpedicao get _agendaDaExpedicao =>
      AgendaDaExpedicao(_salvo.progresso, _agora);

  void _irAExpedicao() {
    _encerrarExpedicaoAntiga();
    Som.jogo.trilha(Trilha.luta);
    _abrir(_Lugar.expedicao);
  }

  void _andarNaExpedicao(Jornada j) {
    _visivel = _salvo.progresso.comJornada(j);
    _guardar(_salvo.com(progresso: _visivel));
  }

  void _guardar(Salvo novo) {
    setState(() => _salvo = novo);
    unawaited(novo.salvar());
  }

  Future<void> _avisarDaCopia() => showDialog<void>(
    context: context,
    builder: (context) => Janela(
      titulo: 'Seu progresso foi recuperado',
      conteudo: Text(
        'Os dados salvos estavam danificados. Voltei para a cópia da última vez '
        'em que o jogo abriu. Confira se falta algum registro de hoje.',
        style: Letras.texto,
      ),
      botoes: [
        Botao(
          rotulo: 'Entendi',
          principal: true,
          aoTocar: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  Future<void> _nomear() async {
    final nome = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoDoNome(atual: _salvo.nome),
    );
    if (nome != null && mounted) _guardar(_salvo.com(nome: nome));
  }

  void _abrir(_Lugar lugar) => setState(() => _lugar = lugar);

  _Lugar get _origem => _doMenu ? _Lugar.menu : _Lugar.santuario;

  /// Os atributos abertos no meio do caminho: depois deles, volta para onde a
  /// pessoa estava.
  void _distribuirAntes() => setState(() {
    _voltaDosAtributos = _lugar;
    _subida = null;
    _lugar = _Lugar.atributos;
  });

  void _fecharAtributos(_Lugar senao) => setState(() {
    _lugar = _voltaDosAtributos ?? senao;
    _voltaDosAtributos = null;
  });

  void _abrirMenu() => setState(() {
    _doMenu = true;
    _lugar = _Lugar.menu;
  });

  void _fecharMenu() => setState(() {
    _doMenu = false;
    _lugar = _Lugar.santuario;
  });

  void _abrirRotina() => setState(() {
    _passoDoFormulario = 1;
    _lugar = _Lugar.formulario;
  });

  void _concluirFormulario(Rotina rotina) {
    Som.jogo.tocar(Efeito.confirmar);
    _guardar(_salvo.comRotina(rotina, _agora));
    if (_salvo.avatar == null) {
      _abrirHeroi();
    } else {
      _fecharMenu();
    }
  }

  void _abrirHeroi() => setState(() {
    _cena = Arena(alturaPainel: _cena.alturaPainel, avatar: _avatar);
    _lugar = _Lugar.heroi;
  });

  void _abrirLoja() => setState(() {
    _cena = Arena(alturaPainel: _cena.alturaPainel, avatar: _avatar);
    _lugar = _Lugar.loja;
  });

  void _comprar(Item item) {
    final depois = _salvo.progresso.comCompra(item);
    if (!depois.tem(item)) return;
    _visivel = depois;
    _guardar(_salvo.com(progresso: depois));
    _usar(item);
    Som.jogo.tocar(Efeito.vitoria, volume: .5);
  }

  void _usar(Item item) {
    Som.jogo.tocar(Efeito.confirmar);
    _guardar(
      _salvo.com(avatar: _avatar.vestindo(_avatar.equipamento.com(item))),
    );
  }

  void _fecharHeroi() => setState(() {
    _cena = _refugio(_cena.alturaPainel);
    _lugar = _origem;
  });

  void _concluirHeroi(Avatar avatar) {
    Som.jogo.tocar(Efeito.confirmar);
    _guardar(_salvo.com(avatar: avatar));
    _doMenu = false;
    _fecharHeroi();
    if (_salvo.nome == null) unawaited(_nomear());
  }

  void _experimentar(Avatar avatar, {required bool atacar}) {
    if (_cena case final Arena arena) {
      unawaited(arena.vestir(avatar, atacar: atacar));
    }
  }

  Future<void> _verEspecial(Avatar avatar) async {
    final arena = _cena;
    if (_mostrandoGolpe || arena is! Arena) return;
    setState(() => _mostrandoGolpe = true);
    await arena.vestir(avatar);
    await arena.lutar(
      Luta.amostra(avatar.equipamento),
      Monstro.comuns[Random().nextInt(Monstro.comuns.length)],
    );
    if (mounted && _cena == arena) setState(() => _mostrandoGolpe = false);
  }

  /// Corta a demonstração: a cena recomeça só com o herói.
  void _pularGolpe(Avatar avatar) => setState(() {
    _cena = Arena(alturaPainel: _cena.alturaPainel, avatar: avatar);
    _mostrandoGolpe = false;
  });

  Semana _semana(Tarefa t) => Semana(
    t,
    _salvo.progresso.registros,
    _rotina.desde,
    _agora,
    ate: _trocaMarcada?.inicio,
  );

  List<Semana> get _semanasDeHoje => [
    for (final t in _rotina.tarefas) _semana(t),
  ];

  void _irLutar() {
    Som.jogo.trilha(Trilha.luta);
    final (abertas, fechadas) = (<Tarefa>[], <Tarefa>[]);
    final rotina = _rotina;
    for (final t in rotina.tarefas) {
      (_semana(t).situacao == Situacao.aberta ? abertas : fechadas).add(t);
    }
    setState(() {
      _rotinaDaLista = rotina;
      _tarefas = [...abertas, ...fechadas];
      _cena = Arena(alturaPainel: _cena.alturaPainel, avatar: _avatar);
      _lugar = _Lugar.lutar;
      _mensagem = null;
      _vencida = null;
      _subida = null;
    });
  }

  Future<void> _registrar(Tarefa tarefa) async {
    final agora = _agora;
    final arena = _cena;
    if (_lutando || arena is! Arena) return;
    // A lista ficou aberta enquanto a semana virou e a rotina mudou.
    if (!identical(_rotinaDaLista, _rotina)) return _irLutar();
    // Ou enquanto o dia virou.
    if (_semana(tarefa).situacao != Situacao.aberta) return _irLutar();
    final antes = _salvo.progresso;
    final (:monstro, :raro) = tarefa.encontro(
      antes.registros.where((r) => r.tarefa == tarefa.id).length,
    );
    final depois = antes.comRegistro(tarefa, agora, raro: raro);
    final ficha = Ficha.de(antes, _avatar);
    final luta = Luta.simular(ficha, monstro, raro: raro);
    _lutando = true;
    _mensagem = monstro.chegou(antes.nivel, raro: raro);
    _vencida = null;
    // Salva antes da luta: fechar o app no meio não perde o registro.
    _guardar(_salvo.comProgresso(depois));
    await arena.lutar(
      luta,
      monstro,
      cores: raro ? coresDoPorte(Porte.raro) : null,
    );
    if (!mounted) return;
    final subiu = depois.nivel > antes.nivel;
    if (subiu) unawaited(arena.celebrar(depois.nivel));
    final antigo = Refugio.doNivel(_avatar.classe, antes.nivel);
    final novo = Refugio.doNivel(_avatar.classe, depois.nivel);
    setState(() {
      _visivel = depois;
      _lutando = false;
      _subida = subiu
          ? (
              antes: ficha,
              depois: Ficha.de(depois, _avatar),
              refugio: novo == antigo ? null : novo,
            )
          : null;
      _mensagem = monstro.caiu;
      _vencida = tarefa;
      _eraRaro = raro;
    });
  }

  /// Tira o registro de hoje, para quem tocou na atividade errada.
  Future<void> _desfazer(Tarefa tarefa) async {
    final r = _salvo.progresso.registroDe(tarefa, _agora);
    if (r == null) return _irLutar();
    final impedimento = _salvo.progresso.impedimentoPara(r);
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => Janela(
        titulo: impedimento == null
            ? 'Desfazer o registro?'
            : 'Não dá mais para desfazer',
        conteudo: impedimento == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Text(
                    '“${tarefa.nome}” volta a ficar aberta hoje. O herói devolve '
                    'a tocha e o que ganhou nessa luta:',
                    style: Letras.texto,
                  ),
                  Ganhos.da(tarefa, raro: r.raro),
                ],
              )
            : Text(switch (impedimento) {
                Impedimento.boss =>
                  'O herói já enfrentou o boss com a força que ganhou aqui.',
                Impedimento.tocha =>
                  'A tocha dessa atividade já foi usada na expedição.',
                Impedimento.moedas =>
                  'As moedas dessa atividade já foram gastas na loja.',
                Impedimento.pontos =>
                  'Os pontos que vieram dela já foram distribuídos.',
              }, style: Letras.texto),
        botoes: impedimento == null
            ? [
                Botao(
                  rotulo: 'Cancelar',
                  aoTocar: () => Navigator.pop(context, false),
                ),
                Botao(
                  rotulo: 'Desfazer',
                  perigoso: true,
                  aoTocar: () => Navigator.pop(context, true),
                ),
              ]
            : [
                Botao(
                  rotulo: 'Entendi',
                  principal: true,
                  aoTocar: () => Navigator.pop(context, false),
                ),
              ],
      ),
    );
    if (sim != true || !mounted || _lutando) return;
    // O dia virou com a janela aberta.
    if (_salvo.progresso.registroDe(tarefa, _agora) != r) return _irLutar();
    _visivel = _salvo.progresso.semRegistro(r);
    _guardar(_salvo.com(progresso: _visivel));
    _irLutar();
    setState(() => _mensagem = 'Registro desfeito.');
  }

  AgendaDoBoss get _agendaDoBoss => AgendaDoBoss(_salvo, _agora);

  /// O boss com a força de agora ou, se ele não está aqui, da próxima visita.
  FichaDoBoss _fichaDoBoss(AgendaDoBoss agenda) {
    final visita = agenda.aberta ?? agenda.proxima;
    return FichaDoBoss(
      agenda.boss,
      visita == null ? 0 : forcaDoBoss(_salvo, visita),
    );
  }

  void _irAoBoss() {
    final agenda = _agendaDoBoss;
    if (agenda.aberta != null) Som.jogo.trilha(Trilha.luta);
    setState(() {
      _duelo = agenda.feito;
      _cena = Arena(
        alturaPainel: _cena.alturaPainel,
        avatar: _avatar,
        boss: agenda.boss,
        bossEsperando: !(_duelo?.venceu ?? false),
      );
      _lugar = _Lugar.boss;
    });
  }

  Future<void> _enfrentar() async {
    final agora = _agora;
    final arena = _cena;
    final agenda = _agendaDoBoss;
    if (_lutando || arena is! Arena) return;
    // A tela ficou aberta até a visita acabar ou o mês virar.
    if (agenda.aberta == null || agenda.boss != arena.boss) return _irAoBoss();
    final boss = _fichaDoBoss(agenda);
    final luta = Luta.contraBoss(Ficha.de(_salvo.progresso, _avatar), boss);
    final Duelo duelo = (
      boss: boss.boss,
      quando: agora,
      forca: boss.forca,
      venceu: luta.venceu,
      sobra: luta.sobra,
    );
    final depois = _salvo.progresso.comDuelo(duelo);
    _lutando = true;
    _doMenu = false;
    // Salva antes da luta: fechar o app no meio não dá outra tentativa.
    _guardar(_salvo.com(progresso: depois));
    await arena.enfrentar(luta, boss.nivel);
    if (!mounted) return;
    setState(() {
      _visivel = depois;
      _duelo = duelo;
      _lutando = false;
    });
  }

  void _voltar() {
    Som.jogo.trilha(Trilha.refugio);
    setState(() {
      _cena = _refugio(_cena.alturaPainel);
      _lugar = _origem;
      _subida = null;
    });
  }

  void _alternarSom() {
    Som.jogo.ligar(!_salvo.som);
    _guardar(_salvo.com(som: !_salvo.som));
  }

  void _alternarPressa() => _guardar(_salvo.com(rapido: !_salvo.rapido));

  void _distribuir(Map<Atributo, int> pontos) {
    _visivel = _salvo.progresso.comPontos(pontos);
    if (_voltaDosAtributos == null) _doMenu = false;
    _fecharAtributos(_Lugar.santuario);
    _guardar(_salvo.com(progresso: _visivel));
    Som.jogo.tocar(Efeito.confirmar);
  }

  /// Passa da versão final para a de teste, ou volta. Cada uma tem o seu jogo.
  Future<void> _trocarDeVersao(bool teste) async {
    final atual = _salvo;
    if (teste == atual.teste) return;
    var outro = _daOutraVersao;
    try {
      outro ??= teste ? await Salvo.carregarTeste() : await Salvo.carregar();
    } on Object {
      // O de verdade não abriu: ao reabrir, o jogo pergunta o que fazer.
    }
    if (teste) outro ??= atual.com(progresso: atual.progresso.paraTeste);
    if (!mounted || !identical(_salvo, atual)) return;
    unawaited(Salvo.lembrarDoTeste(teste).catchError((_) {}));
    if (outro == null) return _avisarQueNaoAbriu();
    if (!teste && outro.diasPulados > 0) {
      outro = outro.semDiasPulados(DateTime.now());
    }
    _daOutraVersao = atual;
    final novo = _semExpedicaoAntiga(
      outro.com(som: atual.som, rapido: atual.rapido),
    );
    _visivel = novo.progresso;
    _guardar(novo);
    setState(() {
      _cena = _refugio(_cena.alturaPainel);
      _passoDoFormulario = 0;
      if (novo.rotina == null) _lugar = _Lugar.formulario;
    });
  }

  Future<void> _avisarQueNaoAbriu() => showDialog<void>(
    context: context,
    builder: (context) => Janela(
      titulo: 'O jogo final não abriu',
      conteudo: Text(
        'Os dados salvos dele estão danificados. Feche o jogo e abra de novo '
        'para ver o que dá para recuperar.',
        style: Letras.texto,
      ),
      botoes: [
        Botao(
          rotulo: 'Entendi',
          principal: true,
          aoTocar: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  void _mudarDeNivel(int nivel) {
    _visivel = _salvo.progresso.comNivel(nivel, _salvo.rotinaEm(_agora));
    _irAoRefugio(_salvo.comProgresso(_visivel));
  }

  /// Guarda o [novo] e, se o herói descansa em outro lugar, troca o cenário.
  void _irAoRefugio(Salvo novo) {
    final antes = _salvo.refugio;
    _guardar(novo);
    if (novo.refugio == antes) return;
    setState(() => _cena = _refugio(_cena.alturaPainel));
  }

  Future<void> _recomecar() async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => Janela(
        titulo: 'Recomeçar do zero?',
        conteudo: Text(
          'Os registros, os pontos, as moedas, as compras, a rotina, a aparência '
          'e o nome do herói da versão de teste serão apagados. O jogo final '
          'continua como está.',
          style: Letras.texto,
        ),
        botoes: [
          Botao(
            rotulo: 'Cancelar',
            aoTocar: () => Navigator.pop(context, false),
          ),
          Botao(
            rotulo: 'Apagar',
            perigoso: true,
            aoTocar: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (sim != true || !mounted) return;
    _visivel = const Progresso([]).paraTeste;
    _guardar(
      Salvo(progresso: _visivel, som: _salvo.som, rapido: _salvo.rapido),
    );
    setState(() {
      _cena = _refugio(_cena.alturaPainel);
      _passoDoFormulario = 0;
      _lugar = _Lugar.formulario;
    });
  }

  /// O formulário deixa à mostra o herói na fogueira. Com o teclado aberto,
  /// usa a tela toda.
  double _alturaDoFormulario(double tela, EdgeInsets margem) {
    final livre = tela - margem.vertical;
    if (livre < 480) return livre;
    return _passoDoFormulario == 0 ? min(340, livre - 150) : livre - 150;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) => Stack(
      fit: StackFit.expand,
      children: [
        // Atrás da tela inicial, nada se toca nem é lido.
        ExcludeFocus(
          excluding: _naAbertura,
          child: ExcludeSemantics(
            excluding: _naAbertura,
            child: _tela(context, espaco.maxHeight),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_naAbertura,
            child: AnimatedSwitcher(
              duration: Duration.zero,
              reverseDuration: duracao(context, 380),
              child: _naAbertura
                  ? TelaInicial(cena: _abertura, aoComecar: _comecar)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _tela(BuildContext context, double alturaDaTela) {
    if (_lugar == _Lugar.expedicao) {
      return TelaExpedicao(
        avatar: _avatar,
        ficha: Ficha.de(_salvo.progresso, _avatar),
        agenda: _agendaDaExpedicao,
        agora: () => _agora,
        som: _salvo.som,
        aoTocarSom: _alternarSom,
        rapido: _salvo.rapido,
        aoMudarPressa: _alternarPressa,
        aoMudar: _andarNaExpedicao,
        aoLutar: _irLutar,
        aoVoltar: _voltar,
      );
    }
    if (_lugar == _Lugar.trofeus) {
      return TelaTrofeus(progresso: _salvo.progresso, aoVoltar: _voltar);
    }
    final margem = MediaQuery.paddingOf(context);
    final altura =
        margem.bottom +
        switch (_lugar) {
          _Lugar.formulario => _alturaDoFormulario(alturaDaTela, margem),
          _Lugar.heroi => PainelHeroi.altura(alturaDaTela, margem),
          _Lugar.santuario => PainelSantuario.altura,
          _Lugar.menu => PainelMenu.altura,
          _Lugar.ajustes => PainelAjustes.altura(
            alturaDaTela,
            teste: _salvo.teste,
            diasPulados: _salvo.diasPulados,
          ),
          _Lugar.atributos => PainelAtributos.altura,
          _Lugar.refugios => PainelRefugios.altura,
          _Lugar.loja => PainelLoja.altura(alturaDaTela),
          _Lugar.lutar when _subida != null => PainelNivel.altura,
          _Lugar.lutar => PainelLutar.altura(alturaDaTela),
          _Lugar.boss when _agendaDoBoss.aberta == null && _duelo == null =>
            PainelBoss.alturaDaEspera,
          _Lugar.boss => PainelBoss.altura,
          _Lugar.expedicao || _Lugar.trofeus => 0.0,
        };
    // Durante a luta a lista não serve para nada: em telas baixas, ela desce e
    // deixa à mostra só a mensagem.
    final visivel = _mostrandoGolpe || _naAbertura
        ? 0.0
        : _lutando && _lugar == _Lugar.boss
        ? margem.bottom + PainelBoss.alturaNaLuta
        : _lutando
        ? min(altura, max(margem.bottom + 96, alturaDaTela - margem.top - 400))
        : altura;
    _cena
      // A luta contra o boss passa sempre no tempo dela.
      ..pressa = _salvo.rapido && _lutando && _lugar == _Lugar.lutar ? 2 : 1
      ..alturaPainel = _naAbertura
          ? margem.bottom + TelaInicial.alturaDoConvite
          : _mostrandoGolpe
          ? alturaDaTela * .3
          : visivel
      ..alturaBarra = margem.top + _Barra.altura;

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: duracao(context, 450),
            layoutBuilder: (atual, anteriores) =>
                Stack(fit: StackFit.expand, children: [...anteriores, ?atual]),
            child: ClipRect(
              key: ObjectKey(_cena),
              child: GameWidget(game: _cena),
            ),
          ),
        ),
        // Tocar no cenário também fecha o menu.
        if (_lugar == _Lugar.menu)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _fecharMenu,
            ),
          ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedSlide(
            offset: Offset(0, _naAbertura ? -1 : 0),
            duration: duracao(context, 320),
            curve: Curves.easeOutCubic,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_lugar != _Lugar.formulario && _lugar != _Lugar.heroi)
                  _Barra(
                    nome: _salvo.nome,
                    progresso: _visivel,
                    aoTocarNome: _lugar == _Lugar.santuario ? _nomear : null,
                    som: _salvo.som,
                    aoTocarSom: _alternarSom,
                  ),
                if (_lugar == _Lugar.santuario && _salvo.rotina != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: BotaoDoBoss(
                        agenda: _agendaDoBoss,
                        aoTocar: _irAoBoss,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_mostrandoGolpe)
          Positioned(
            left: 20,
            right: 20,
            bottom: margem.bottom + 14,
            child: Botao(
              rotulo: 'Voltar à loja',
              aoTocar: () {
                if (_cena case final Arena arena) _pularGolpe(arena.avatar);
              },
            ),
          ),
        AnimatedPositioned(
          duration: duracao(context, 220),
          curve: Curves.easeOutCubic,
          left: 0,
          right: 0,
          bottom: visivel - altura,
          height: altura,
          child: Moldura(
            padding: EdgeInsets.fromLTRB(0, _respiro, 0, margem.bottom),
            // Durante o deslize, o conteúdo já tem o tamanho final. A margem fica
            // dentro do corte, que não alcança o número no canto de um botão.
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: altura - margem.bottom - _respiro - Moldura.beirada,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: switch (_lugar) {
                    _Lugar.formulario => Formulario(
                      atual: _salvo.troca?.rotina ?? _salvo.rotina,
                      inicio: _salvo.inicioDaTroca(_agora),
                      jaJoga: _salvo.progresso.registros.isNotEmpty,
                      agora: _agora,
                      aoTerminar: _concluirFormulario,
                      aoCancelar: () => _abrir(_origem),
                      aoMudarDePasso: (passo) =>
                          setState(() => _passoDoFormulario = passo),
                    ),
                    _Lugar.heroi => PainelHeroi(
                      atual: _salvo.avatar,
                      progresso: _salvo.progresso,
                      aoMudar: _experimentar,
                      aoTerminar: _concluirHeroi,
                      aoCancelar: _fecharHeroi,
                    ),
                    _Lugar.santuario => PainelSantuario(
                      pontosLivres: _salvo.progresso.pontosLivres,
                      recado: _recado,
                      temLuta: _semanasDeHoje.any(
                        (s) => s.situacao == Situacao.aberta,
                      ),
                      expedicao: _agendaDaExpedicao,
                      aoLutar: _irLutar,
                      aoAbrirExpedicao: _irAExpedicao,
                      aoAbrirLoja: _abrirLoja,
                      aoAbrirMenu: _abrirMenu,
                    ),
                    _Lugar.menu => PainelMenu(
                      avatar: _avatar,
                      pontosLivres: _salvo.progresso.pontosLivres,
                      boss: _agendaDoBoss,
                      aoAbrirHeroi: _abrirHeroi,
                      aoAbrirAtributos: () => _abrir(_Lugar.atributos),
                      aoAbrirRotina: _abrirRotina,
                      aoAbrirCenario: () => _abrir(_Lugar.refugios),
                      aoAbrirTrofeus: () => _abrir(_Lugar.trofeus),
                      aoAbrirBoss: _irAoBoss,
                      // Hoje só há atalhos de teste nos ajustes.
                      aoAbrirAjustes: versaoDeTeste
                          ? () => _abrir(_Lugar.ajustes)
                          : null,
                      aoVoltar: _fecharMenu,
                    ),
                    _Lugar.ajustes => PainelAjustes(
                      teste: _salvo.teste,
                      aoTrocarDeVersao: _trocarDeVersao,
                      nivel: _salvo.progresso.nivel,
                      aoMudarDeNivel: _mudarDeNivel,
                      boss: _agendaDoBoss.boss,
                      aoEscolherBoss: (b) =>
                          _guardar(_salvo.com(bossDeTeste: b)),
                      agora: _agora,
                      aoPularDia: () {
                        _guardar(
                          _salvo.com(diasPulados: _salvo.diasPulados + 1),
                        );
                        _encerrarExpedicaoAntiga();
                      },
                      diasPulados: _salvo.diasPulados,
                      aoVoltarParaHoje: () {
                        _guardar(_salvo.semDiasPulados(DateTime.now()));
                        _encerrarExpedicaoAntiga();
                      },
                      aoRecomecar: _salvo.progresso.registros.isEmpty
                          ? null
                          : _recomecar,
                      aoVoltar: () => _abrir(_origem),
                    ),
                    _Lugar.atributos => PainelAtributos(
                      progresso: _salvo.progresso,
                      avatar: _avatar,
                      aoConfirmar: _distribuir,
                      aoVoltar: () => _fecharAtributos(_origem),
                    ),
                    _Lugar.refugios => PainelRefugios(
                      classe: _avatar.classe,
                      nivel: _salvo.progresso.nivel,
                      atual: _salvo.refugio,
                      aoEscolher: (r) => _irAoRefugio(_salvo.comRefugio(r)),
                      aoVoltar: () => _abrir(_origem),
                    ),
                    _Lugar.loja => PainelLoja(
                      avatar: _avatar,
                      progresso: _salvo.progresso,
                      aoProvar: _experimentar,
                      aoVerEspecial: _verEspecial,
                      aoComprar: _comprar,
                      aoUsar: _usar,
                      aoVoltar: _fecharHeroi,
                    ),
                    _Lugar.lutar when _subida != null => PainelNivel(
                      antes: _subida!.antes,
                      depois: _subida!.depois,
                      pontosLivres: _salvo.progresso.pontosLivres,
                      refugio: _subida!.refugio,
                      aoDistribuir: _distribuirAntes,
                      aoContinuar: () => setState(() => _subida = null),
                    ),
                    _Lugar.lutar => PainelLutar(
                      semanas: [for (final t in _tarefas) _semana(t)],
                      agora: _agora,
                      lutando: _lutando,
                      rapido: _salvo.rapido,
                      aoMudarPressa: _alternarPressa,
                      mensagem: _mensagem,
                      vencida: _vencida,
                      eraRaro: _eraRaro,
                      aoEscolher: _registrar,
                      aoDesfazer: _desfazer,
                      aoVoltar: _voltar,
                    ),
                    _Lugar.boss => _painelDoBoss(),
                    _Lugar.expedicao ||
                    _Lugar.trofeus => const SizedBox.shrink(),
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _painelDoBoss() {
    final agenda = _agendaDoBoss;
    return PainelBoss(
      agenda: agenda,
      boss: _fichaDoBoss(agenda),
      heroi: Ficha.de(_salvo.progresso, _avatar),
      lutando: _lutando,
      pontosLivres: _salvo.progresso.pontosLivres,
      resultado: _duelo,
      aoDistribuir: _distribuirAntes,
      aoEnfrentar: _enfrentar,
      aoVoltar: _voltar,
    );
  }

  /// A frase do refúgio, com a novidade mais próxima.
  String get _recado {
    final proximo = Refugio.depoisDoNivel(
      _avatar.classe,
      _salvo.progresso.nivel,
    );
    // Vem antes de tudo: o que falta dela se perde quando o dia vira.
    if (_agendaDaExpedicao.emAndamento case final j?) {
      return 'A expedição parou na sala ${j.sala}. A masmorra espera seu herói '
          'até as ${viradaDoDia}h.';
    }
    final agenda = _agendaDoBoss;
    if (agenda.aberta case final visita?) {
      final fim = diasAte(agenda.hoje, visita.fim) == 0
          ? 'ainda hoje'
          : 'até ${diasLongos[visita.fim.weekday - 1]}';
      return '${agenda.boss.nome} acordou! Toque '
          '${agenda.boss.feminino ? 'nela' : 'nele'} para lutar $fim.';
    }
    final hoje = recadoDoDia(
      _semanasDeHoje,
      masmorra: _agendaDaExpedicao.podeEntrar,
    );
    if (_trocaMarcada != null) {
      return '$hoje Sua rotina nova começa na segunda-feira.';
    }
    return '$hoje'
        '${proximo == null ? '' : ' Novo refúgio no nível ${proximo.nivel}.'}';
  }
}

/// Nome, nível e XP, sempre no alto da tela.
class _Barra extends StatelessWidget {
  /// Sem contar a margem do alto do celular.
  static const altura = 88.0;

  const _Barra({
    required this.nome,
    required this.progresso,
    required this.aoTocarNome,
    required this.som,
    required this.aoTocarSom,
  });

  final String? nome;
  final Progresso progresso;
  final VoidCallback? aoTocarNome;
  final bool som;
  final VoidCallback aoTocarSom;

  @override
  Widget build(BuildContext context) {
    final meta = Progresso.xpDoNivel(progresso.nivel);
    final forte = Letras.nome.copyWith(height: 1);
    return Moldura(
      noTopo: true,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 2,
        20,
        8,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    hint: 'Mudar o nome do herói',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: aoTocarNome,
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              nome ?? 'Dar um nome',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: forte,
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (aoTocarNome != null)
                            const Icone(Desenhos.lapis, cor: Cores.apagado),
                          const SizedBox(width: 10),
                        ],
                      ),
                    ),
                  ),
                ),
                Text(
                  'Nível ${progresso.nivel}',
                  style: forte.copyWith(color: Cores.ouroClaro),
                ),
                _BotaoDaBarra(
                  som ? 'Desligar o som' : 'Ligar o som',
                  som ? Desenhos.som : Desenhos.semSom,
                  cor: som ? Cores.texto : Cores.apagado,
                  aoTocar: aoTocarSom,
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(child: BarraDeXp(fracao: progresso.xp / meta)),
              const SizedBox(width: 10),
              Text(
                '${progresso.xp}/$meta XP',
                style: Letras.texto.copyWith(height: 1),
              ),
              const SizedBox(width: 14),
              Moedas(progresso.moedas),
            ],
          ),
        ],
      ),
    );
  }
}

/// Ícone encostado à direita, com espaço para o dedo.
class _BotaoDaBarra extends StatelessWidget {
  const _BotaoDaBarra(
    this.rotulo,
    this.desenho, {
    required this.cor,
    required this.aoTocar,
  });

  final String rotulo;
  final List<String> desenho;
  final Color cor;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: rotulo,
    aoTocar: aoTocar,
    construir: (apertado) => SizedBox(
      width: 44,
      height: 44,
      child: Align(
        alignment: Alignment.centerRight,
        child: Icone(desenho, cor: apertado ? Cores.osso : cor),
      ),
    ),
  );
}

class _DialogoDoNome extends StatefulWidget {
  const _DialogoDoNome({required this.atual});

  final String? atual;

  @override
  State<_DialogoDoNome> createState() => _DialogoDoNomeState();
}

class _DialogoDoNomeState extends State<_DialogoDoNome> {
  late final _campo = TextEditingController(text: widget.atual);

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _salvar() {
    final nome = _campo.text.trim();
    if (nome.isNotEmpty) Navigator.pop(context, nome);
  }

  @override
  Widget build(BuildContext context) => Janela(
    titulo: 'Como seu herói se chama?',
    conteudo: TextField(
      controller: _campo,
      autofocus: true,
      maxLength: 16,
      textCapitalization: TextCapitalization.words,
      onSubmitted: (_) => _salvar(),
      cursorColor: Cores.bronze,
      style: Letras.nome,
      decoration: campoDeTexto(dica: 'Nome do herói'),
      buildCounter: contador,
    ),
    botoes: [
      Botao(rotulo: 'Agora não', aoTocar: () => Navigator.pop(context)),
      Botao(rotulo: 'Salvar', principal: true, aoTocar: _salvar),
    ],
  );
}
