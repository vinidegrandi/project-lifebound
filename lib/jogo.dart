import 'dart:async';
import 'dart:math';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'arena.dart';
import 'atividades.dart';
import 'avatar.dart';
import 'boss.dart';
import 'cena.dart';
import 'formulario.dart';
import 'equipamento.dart';
import 'ficha.dart';
import 'luta.dart';
import 'painel_ajustes.dart';
import 'painel_atributos.dart';
import 'painel_boss.dart';
import 'painel_heroi.dart';
import 'painel_loja.dart';
import 'painel_lutar.dart';
import 'painel_santuario.dart';
import 'progresso.dart';
import 'refugios.dart';
import 'rotina.dart';
import 'santuario.dart';
import 'som.dart';
import 'visual.dart';

enum _Lugar {
  formulario,
  heroi,
  santuario,
  atributos,
  ajustes,
  loja,
  lutar,
  boss,
}

/// O santuário é o ponto de partida; a luta, os atributos e a rotina se abrem a
/// partir dele. Quem ainda não tem rotina passa primeiro pelo formulário.
class Jogo extends StatefulWidget {
  const Jogo({super.key, required this.salvo});

  final Salvo salvo;

  @override
  State<Jogo> createState() => _JogoState();
}

class _JogoState extends State<Jogo> with WidgetsBindingObserver {
  late Salvo _salvo = widget.salvo;

  /// O que a barra mostra. Só alcança o salvo quando o monstro cai.
  late Progresso _visivel = widget.salvo.progresso;
  late _Lugar _lugar = _salvo.rotina == null
      ? _Lugar.formulario
      : _salvo.avatar == null
      ? _Lugar.heroi
      : _Lugar.santuario;
  late Cena _cena = _lugar == _Lugar.heroi
      ? Arena(alturaPainel: PainelSantuario.altura, avatar: _avatar)
      : _refugio(PainelSantuario.altura);
  int _passoDoFormulario = 0;

  /// A ordem da lista de lutas, que não muda enquanto ela está aberta, e a
  /// rotina de onde ela saiu.
  List<Tarefa> _tarefas = const [];
  Rotina? _rotinaDaLista;
  bool _lutando = false;

  /// A luta contra o boss que acabou de acontecer.
  Duelo? _duelo;

  /// A loja desce para o golpe especial aparecer na tela toda.
  bool _mostrandoGolpe = false;
  bool _subiuDeNivel = false;
  Refugio? _refugioNovo;
  String? _mensagem;

  Santuario _refugio(double alturaPainel) => Santuario(
    alturaPainel: alturaPainel,
    refugio: Refugio.doNivel(_salvo.progresso.nivel),
    avatar: _avatar,
    trofeus: _salvo.progresso.trofeus,
  );

  /// Até a pessoa criar o próprio herói, vale o cavaleiro padrão.
  Avatar get _avatar => _salvo.avatar ?? const Avatar();

  DateTime get _agora {
    final hoje = DateTime.now();
    // Soma no calendário, e não em horas, por causa do horário de verão.
    return DateTime(
      hoje.year,
      hoje.month,
      hoje.day + _salvo.diasPulados,
      hoje.hour,
      hoje.minute,
      hoje.second,
    );
  }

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
    Som.jogo
      ..ligar(_salvo.som)
      ..preparar()
      ..trilha(Trilha.refugio);
    if (_lugar == _Lugar.santuario && _salvo.nome == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _nomear());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Ao reabrir no dia seguinte, o botão precisa ser liberado.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  void _guardar(Salvo novo) {
    setState(() => _salvo = novo);
    unawaited(novo.salvar());
  }

  Future<void> _nomear() async {
    final nome = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoDoNome(atual: _salvo.nome),
    );
    if (nome != null && mounted) _guardar(_salvo.com(nome: nome));
  }

  void _abrir(_Lugar lugar) => setState(() => _lugar = lugar);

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
      setState(() => _lugar = _Lugar.santuario);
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
    _lugar = _Lugar.santuario;
  });

  void _concluirHeroi(Avatar avatar) {
    Som.jogo.tocar(Efeito.confirmar);
    _guardar(_salvo.com(avatar: avatar));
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
      Monstro.values[Random().nextInt(Monstro.values.length)],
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
    });
  }

  Future<void> _registrar(Tarefa tarefa) async {
    final agora = _agora;
    final arena = _cena;
    if (_lutando || arena is! Arena) return;
    // A lista ficou aberta enquanto a semana virou e a rotina mudou.
    if (!identical(_rotinaDaLista, _rotina)) return _irLutar();
    if (_semana(tarefa).situacao != Situacao.aberta) return;
    final antes = _salvo.progresso;
    final monstro = tarefa.monstro;
    final depois = antes.comRegistro(tarefa, agora);
    final luta = Luta.simular(Ficha.de(antes, _avatar), monstro);
    _lutando = true;
    _subiuDeNivel = false;
    _mensagem = monstro.chegou(antes.nivel);
    // Salva antes da luta: fechar o app no meio não perde o registro.
    _guardar(_salvo.com(progresso: depois));
    await arena.lutar(luta, monstro);
    if (!mounted) return;
    final antigo = Refugio.doNivel(antes.nivel);
    final novo = Refugio.doNivel(depois.nivel);
    setState(() {
      _visivel = depois;
      _lutando = false;
      _subiuDeNivel = depois.nivel > antes.nivel;
      _refugioNovo = novo == antigo ? null : novo;
      _mensagem =
          '${monstro.caiu} ${descreverPontos(tarefa.pontos)}, '
          '+${tarefa.atividade.xp}\u00A0XP '
          'e +${tarefa.atividade.moedas}\u00A0moedas.';
    });
    if (_subiuDeNivel) Som.jogo.tocar(Efeito.nivel, volume: .8);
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
      _lugar = _Lugar.santuario;
      _subiuDeNivel = false;
    });
  }

  void _alternarSom() {
    Som.jogo.ligar(!_salvo.som);
    _guardar(_salvo.com(som: !_salvo.som));
  }

  void _distribuir(Map<Atributo, int> pontos) {
    _visivel = _salvo.progresso.comPontos(pontos);
    _lugar = _Lugar.santuario;
    _guardar(_salvo.com(progresso: _visivel));
    Som.jogo.tocar(Efeito.confirmar);
  }

  Future<void> _recomecar() async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Cores.painel,
        shape: const RoundedRectangleBorder(),
        title: const Text('Recomeçar do zero?'),
        content: const Text(
          'Os registros, os pontos, as moedas, as compras, a rotina, a aparência '
          'e o nome do herói serão apagados deste aparelho.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Cores.texto)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Apagar', style: TextStyle(color: Cores.perigo)),
          ),
        ],
      ),
    );
    if (sim != true || !mounted) return;
    _visivel = const Progresso([]);
    _guardar(Salvo(som: _salvo.som));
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
    builder: (context, espaco) => _tela(context, espaco.maxHeight),
  );

  Widget _tela(BuildContext context, double alturaDaTela) {
    final margem = MediaQuery.paddingOf(context);
    final altura =
        margem.bottom +
        switch (_lugar) {
          _Lugar.formulario => _alturaDoFormulario(alturaDaTela, margem),
          _Lugar.heroi => PainelHeroi.altura(alturaDaTela, margem),
          _Lugar.santuario => PainelSantuario.altura,
          _Lugar.ajustes => PainelAjustes.altura,
          _Lugar.atributos => PainelAtributos.altura,
          _Lugar.loja => PainelLoja.altura(alturaDaTela),
          _Lugar.lutar => PainelLutar.altura(alturaDaTela),
          _Lugar.boss => PainelBoss.altura,
        };
    // Durante a luta a lista não serve para nada: em telas baixas, ela desce e
    // deixa à mostra só a mensagem.
    final visivel = _mostrandoGolpe
        ? 0.0
        : _lutando && _lugar == _Lugar.boss
        ? margem.bottom + PainelBoss.alturaNaLuta
        : _lutando
        ? min(altura, max(margem.bottom + 96, alturaDaTela - margem.top - 400))
        : altura;
    _cena
      ..alturaPainel = _mostrandoGolpe ? alturaDaTela * .3 : visivel
      ..alturaBarra = margem.top + _Barra.altura;

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            layoutBuilder: (atual, anteriores) =>
                Stack(fit: StackFit.expand, children: [...anteriores, ?atual]),
            child: ClipRect(
              key: ObjectKey(_cena),
              child: GameWidget(game: _cena),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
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
                  aoTocarAjustes: _lugar == _Lugar.santuario
                      ? () => _abrir(_Lugar.ajustes)
                      : null,
                ),
              if (_lugar == _Lugar.santuario && _salvo.rotina != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 14, 0),
                    child: BotaoDoBoss(
                      agenda: _agendaDoBoss,
                      aoTocar: _irAoBoss,
                    ),
                  ),
                ),
              if (_subiuDeNivel) ...[
                const SizedBox(height: 14),
                _SubiuDeNivel(nivel: _visivel.nivel, refugio: _refugioNovo),
              ],
            ],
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
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          left: 0,
          right: 0,
          bottom: visivel - altura,
          height: altura,
          child: Moldura(
            padding: EdgeInsets.fromLTRB(0, 14, 0, margem.bottom),
            // Durante o deslize, o conteúdo já tem o tamanho final. A margem fica
            // dentro do corte, que não alcança o número no canto de um botão.
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: altura - margem.bottom - 20,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: switch (_lugar) {
                    _Lugar.formulario => Formulario(
                      atual: _salvo.troca?.rotina ?? _salvo.rotina,
                      inicio: _salvo.inicioDaTroca(_agora),
                      jaJoga: _salvo.progresso.registros.isNotEmpty,
                      agora: _agora,
                      aoTerminar: _concluirFormulario,
                      aoCancelar: () => _abrir(_Lugar.santuario),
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
                      avatar: _avatar,
                      pontosLivres: _salvo.progresso.pontosLivres,
                      recado: _recado,
                      aoLutar: _irLutar,
                      aoAbrirLoja: _abrirLoja,
                      aoAbrirAtributos: () => _abrir(_Lugar.atributos),
                      aoAbrirHeroi: _abrirHeroi,
                      aoAbrirRotina: _abrirRotina,
                    ),
                    _Lugar.ajustes => PainelAjustes(
                      agora: _agora,
                      aoPularDia: () => _guardar(
                        _salvo.com(diasPulados: _salvo.diasPulados + 1),
                      ),
                      aoRecomecar: _salvo.progresso.registros.isEmpty
                          ? null
                          : _recomecar,
                      aoVoltar: () => _abrir(_Lugar.santuario),
                    ),
                    _Lugar.atributos => PainelAtributos(
                      progresso: _salvo.progresso,
                      avatar: _avatar,
                      aoConfirmar: _distribuir,
                      aoVoltar: () => _abrir(_Lugar.santuario),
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
                    _Lugar.lutar => PainelLutar(
                      semanas: [for (final t in _tarefas) _semana(t)],
                      agora: _agora,
                      lutando: _lutando,
                      mensagem: _mensagem,
                      aoEscolher: _registrar,
                      aoVoltar: _voltar,
                    ),
                    _Lugar.boss => _painelDoBoss(),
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
      resultado: _duelo,
      aoEnfrentar: _enfrentar,
      aoVoltar: _voltar,
    );
  }

  /// A frase do refúgio, com a novidade mais próxima.
  String get _recado {
    final proximo = Refugio.depoisDoNivel(_salvo.progresso.nivel);
    final agenda = _agendaDoBoss;
    if (agenda.aberta case final visita?) {
      final fim = diasAte(agenda.hoje, visita.fim) == 0
          ? 'ainda hoje'
          : 'até ${diasLongos[visita.fim.weekday - 1]}';
      return '${agenda.boss.nome} acordou! Toque '
          '${agenda.boss.feminino ? 'nela' : 'nele'} para lutar $fim.';
    }
    if (_trocaMarcada != null) {
      return 'O que você fez hoje? Sua rotina nova começa na segunda-feira.';
    }
    return 'O que você fez hoje? Registre e veja seu herói lutar.'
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
    required this.aoTocarAjustes,
  });

  final String? nome;
  final Progresso progresso;
  final VoidCallback? aoTocarNome;
  final bool som;
  final VoidCallback aoTocarSom;

  /// Nulo onde os ajustes não se abrem: o botão some.
  final VoidCallback? aoTocarAjustes;

  @override
  Widget build(BuildContext context) {
    final meta = Progresso.xpDoNivel(progresso.nivel);
    const forte = TextStyle(fontSize: 28, height: 1, color: Cores.osso);
    return Moldura(
      noTopo: true,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 2,
        20,
        10,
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
                if (aoTocarAjustes case final aoTocar?)
                  _BotaoDaBarra(
                    'Ajustes',
                    Desenhos.engrenagem,
                    cor: Cores.texto,
                    aoTocar: aoTocar,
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
                style: const TextStyle(
                  fontSize: 19,
                  height: 1,
                  color: Cores.texto,
                ),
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
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: rotulo,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: aoTocar,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Align(
          alignment: Alignment.centerRight,
          child: Icone(desenho, cor: cor),
        ),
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
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Cores.painel,
    shape: const RoundedRectangleBorder(),
    title: const Text('Como seu herói se chama?'),
    content: TextField(
      controller: _campo,
      autofocus: true,
      maxLength: 16,
      textCapitalization: TextCapitalization.words,
      onSubmitted: (_) => _salvar(),
      cursorColor: Cores.ouro,
      style: const TextStyle(fontSize: 26, color: Cores.osso),
      decoration: const InputDecoration(
        hintText: 'Nome do herói',
        hintStyle: TextStyle(color: Cores.apagado),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Cores.ouro, width: 3),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Agora não', style: TextStyle(color: Cores.texto)),
      ),
      TextButton(
        onPressed: _salvar,
        child: const Text('Salvar', style: TextStyle(color: Cores.ouroClaro)),
      ),
    ],
  );
}

class _SubiuDeNivel extends StatelessWidget {
  const _SubiuDeNivel({required this.nivel, required this.refugio});

  final int nivel;

  /// Refúgio que se abriu com este nível, se houver.
  final Refugio? refugio;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeOutBack,
    builder: (context, t, filho) => Transform.scale(scaleY: t, child: filho),
    child: ColoredBox(
      color: const Color(0xE61D1830),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text(
              'Você chegou ao nível $nivel!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, color: Cores.ouroClaro),
            ),
            Text(
              refugio == null
                  ? '+${Progresso.pontosPorNivel} pontos de atributo'
                  : '+${Progresso.pontosPorNivel} pontos. '
                        'Novo refúgio: ${refugio!.nome}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, color: Cores.osso),
            ),
          ],
        ),
      ),
    ),
  );
}
