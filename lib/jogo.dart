import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'arena.dart';
import 'cena.dart';
import 'luta.dart';
import 'painel_atributos.dart';
import 'progresso.dart';
import 'santuario.dart';
import 'visual.dart';

enum _Lugar { santuario, atributos, luta }

/// O santuário é o ponto de partida; a luta e os atributos se abrem a partir dele.
class Jogo extends StatefulWidget {
  const Jogo({super.key, required this.salvo});

  final Salvo salvo;

  @override
  State<Jogo> createState() => _JogoState();
}

class _JogoState extends State<Jogo> with WidgetsBindingObserver {
  static const _alturaPainel = 206.0;

  late Salvo _salvo = widget.salvo;

  /// O que a barra mostra. Só alcança o salvo quando o monstro cai.
  late Progresso _visivel = widget.salvo.progresso;
  Cena _cena = Santuario(alturaPainel: _alturaPainel);
  _Lugar _lugar = _Lugar.santuario;
  bool _lutando = false;
  bool _subiuDeNivel = false;
  String _mensagem = '';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_salvo.nome == null) {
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

  Future<void> _treinar() async {
    final agora = _agora;
    if (_lutando || !_salvo.progresso.podeTreinar(agora)) return;
    final antes = _salvo.progresso;
    final depois = antes.comTreino(agora);
    final luta = Luta.simular(
      forca: antes.valor(Atributo.forca),
      inteligencia: antes.valor(Atributo.inteligencia),
      estamina: antes.valor(Atributo.estamina),
      nivel: antes.nivel,
    );
    final arena = Arena(alturaPainel: _cena.alturaPainel);
    _cena = arena;
    _lugar = _Lugar.luta;
    _lutando = true;
    _subiuDeNivel = false;
    _mensagem = 'Você treinou. Um Brutamontes apareceu!';
    // Salva antes da luta: fechar o app no meio não perde o treino.
    _guardar(_salvo.com(progresso: depois));
    await arena.lutar(luta);
    if (!mounted) return;
    final pontos = depois.pontosLivres - antes.pontosLivres;
    setState(() {
      _visivel = depois;
      _lutando = false;
      _subiuDeNivel = depois.nivel > antes.nivel;
      _mensagem =
          'O Brutamontes caiu! +1 de força e +${Progresso.xpPorTreino} de XP'
          '${pontos > 0 ? ', e $pontos pontos para distribuir' : ''}.';
    });
  }

  void _voltar() => setState(() {
    _cena = Santuario(alturaPainel: _cena.alturaPainel);
    _lugar = _Lugar.santuario;
    _subiuDeNivel = false;
  });

  void _distribuir(Map<Atributo, int> pontos) {
    _visivel = _salvo.progresso.comPontos(pontos);
    _lugar = _Lugar.santuario;
    _guardar(_salvo.com(progresso: _visivel));
  }

  Future<void> _recomecar() async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Cores.painel,
        shape: const RoundedRectangleBorder(),
        title: const Text('Recomeçar do zero?'),
        content: const Text(
          'Os treinos, os pontos e o nome do herói serão apagados deste aparelho.',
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
    _guardar(const Salvo());
    await _nomear();
  }

  @override
  Widget build(BuildContext context) {
    final margem = MediaQuery.paddingOf(context);
    final altura =
        margem.bottom +
        (_lugar == _Lugar.atributos ? PainelAtributos.altura : _alturaPainel);
    _cena.alturaPainel = altura;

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
              _Barra(
                nome: _salvo.nome,
                progresso: _visivel,
                aoTocarNome: _lugar == _Lugar.santuario ? _nomear : null,
              ),
              if (_subiuDeNivel) ...[
                const SizedBox(height: 14),
                _SubiuDeNivel(nivel: _visivel.nivel),
              ],
            ],
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          left: 0,
          right: 0,
          bottom: 0,
          height: altura,
          child: Moldura(
            padding: EdgeInsets.fromLTRB(20, 14, 20, margem.bottom),
            // Durante o deslize, o conteúdo já tem o tamanho final.
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: altura - margem.bottom - 20,
                child: switch (_lugar) {
                  _Lugar.santuario => _painelDoSantuario(),
                  _Lugar.atributos => PainelAtributos(
                    progresso: _salvo.progresso,
                    aoConfirmar: _distribuir,
                    aoVoltar: () => setState(() => _lugar = _Lugar.santuario),
                  ),
                  _Lugar.luta => _painelDaLuta(),
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _painelDoSantuario() {
    final livre = _salvo.progresso.podeTreinar(_agora);
    return Column(
      children: [
        Expanded(
          child: _Aviso(
            livre
                ? 'Foi à academia hoje? Registre e veja seu herói lutar.'
                : 'Treino de hoje registrado. Descanse.',
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Botao(
                rotulo: 'Atributos',
                desenho: Desenhos.escudo,
                selo: _salvo.progresso.pontosLivres,
                aoTocar: () => setState(() => _lugar = _Lugar.atributos),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Botao(
                rotulo: livre ? 'Academia' : 'Amanhã',
                desenho: Desenhos.halter,
                principal: true,
                aoTocar: livre ? _treinar : null,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Discreto(
                'Teste: pular para amanhã',
                livre
                    ? null
                    : () => _guardar(
                        _salvo.com(diasPulados: _salvo.diasPulados + 1),
                      ),
              ),
              _Discreto(
                'Recomeçar',
                _salvo.progresso.treinos.isEmpty ? null : _recomecar,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _painelDaLuta() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: _Aviso(_mensagem)),
      Botao(
        rotulo: _lutando ? 'Lutando...' : 'Voltar ao santuário',
        principal: true,
        aoTocar: _lutando ? null : _voltar,
      ),
      const SizedBox(height: 16),
    ],
  );
}

/// Nome, nível e XP, sempre no alto da tela.
class _Barra extends StatelessWidget {
  const _Barra({
    required this.nome,
    required this.progresso,
    required this.aoTocarNome,
  });

  final String? nome;
  final Progresso progresso;
  final VoidCallback? aoTocarNome;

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
            ],
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      texto,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 22, height: 1.1, color: Cores.texto),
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
  const _SubiuDeNivel({required this.nivel});

  final int nivel;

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
        child: Text(
          'Você chegou ao nível $nivel!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 32, color: Cores.ouroClaro),
        ),
      ),
    ),
  );
}

class _Discreto extends StatelessWidget {
  const _Discreto(this.texto, this.aoTocar);

  final String texto;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: aoTocar,
    style: TextButton.styleFrom(
      foregroundColor: Cores.texto,
      disabledForegroundColor: Cores.apagado,
      padding: EdgeInsets.zero,
      textStyle: const TextStyle(fontFamily: 'Jersey', fontSize: 19),
    ),
    child: Text(texto),
  );
}
