import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'arena.dart';
import 'luta.dart';
import 'progresso.dart';
import 'visual.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(LifeboundApp(salvo: await Salvo.carregar()));
}

class LifeboundApp extends StatelessWidget {
  const LifeboundApp({super.key, required this.salvo});

  final Salvo salvo;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Lifebound',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Jersey',
      scaffoldBackgroundColor: Cores.noite,
    ),
    home: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: TelaDaLuta(salvo: salvo),
        ),
      ),
    ),
  );
}

class TelaDaLuta extends StatefulWidget {
  const TelaDaLuta({super.key, required this.salvo});

  final Salvo salvo;

  @override
  State<TelaDaLuta> createState() => _TelaDaLutaState();
}

class _TelaDaLutaState extends State<TelaDaLuta> with WidgetsBindingObserver {
  static const _alturaPainel = 268.0;

  late Salvo _salvo = widget.salvo;

  /// O que o painel mostra. Só alcança o salvo quando o monstro cai.
  late Progresso _visivel = widget.salvo.progresso;
  Arena? _arena;
  bool _lutando = false;
  bool _subiuDeNivel = false;
  String? _mensagem;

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

  Future<void> _treinar() async {
    final agora = _agora;
    if (_lutando || !_salvo.progresso.podeTreinar(agora)) return;
    final antes = _salvo.progresso;
    final luta = Luta.simular(forca: antes.forca, nivel: antes.nivel);
    setState(() {
      _salvo = Salvo(
        progresso: antes.comTreino(agora),
        diasPulados: _salvo.diasPulados,
      );
      _lutando = true;
      _subiuDeNivel = false;
      _mensagem = 'Você treinou. Um Brutamontes apareceu!';
    });
    // Salva antes da luta: fechar o app no meio não perde o treino.
    unawaited(_salvo.salvar());
    await _arena!.lutar(luta);
    if (!mounted) return;
    final depois = _salvo.progresso;
    setState(() {
      _visivel = depois;
      _lutando = false;
      _subiuDeNivel = depois.nivel > antes.nivel;
      _mensagem =
          'Você treinou, e o Brutamontes caiu.\n'
          '+${depois.forca - antes.forca} de força, +${Progresso.xpPorTreino} de XP';
    });
  }

  void _pularDia() {
    setState(() {
      _salvo = Salvo(
        progresso: _salvo.progresso,
        diasPulados: _salvo.diasPulados + 1,
      );
      _subiuDeNivel = false;
      _mensagem = null;
    });
    unawaited(_salvo.salvar());
  }

  Future<void> _recomecar() async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Cores.painel,
        shape: const RoundedRectangleBorder(),
        title: const Text('Recomeçar do zero?'),
        content: const Text(
          'Os treinos registrados neste aparelho serão apagados.',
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
    setState(() {
      _salvo = const Salvo();
      _visivel = _salvo.progresso;
      _subiuDeNivel = false;
      _mensagem = null;
    });
    unawaited(_salvo.salvar());
  }

  @override
  Widget build(BuildContext context) {
    final margem = MediaQuery.paddingOf(context);
    final altura = _alturaPainel + margem.bottom;
    final arena = _arena ??= Arena(alturaPainel: altura);
    arena.alturaPainel = altura;
    final livre = _salvo.progresso.podeTreinar(_agora);

    return Stack(
      children: [
        Positioned.fill(
          child: ClipRect(child: GameWidget(game: arena)),
        ),
        Positioned(
          top: margem.top + 12,
          left: 0,
          right: 0,
          child: const Text(
            'Lifebound',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Jacquard',
              fontSize: 52,
              height: 1,
              color: Cores.osso,
              shadows: [Shadow(color: Cores.contorno, offset: Offset(0, 3))],
            ),
          ),
        ),
        if (_subiuDeNivel)
          Positioned(
            top: margem.top + 78,
            left: 0,
            right: 0,
            child: _SubiuDeNivel(nivel: _visivel.nivel),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: altura,
          child: Moldura(
            padding: EdgeInsets.fromLTRB(20, 18, 20, margem.bottom + 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Atributos(progresso: _visivel),
                Expanded(
                  child: Center(
                    child: Text(
                      _mensagem ??
                          (livre
                              ? 'Foi à academia hoje? Registre e veja seu herói lutar.'
                              : 'Treino de hoje registrado.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.1,
                        color: Cores.texto,
                      ),
                    ),
                  ),
                ),
                BotaoAcademia(
                  rotulo: _lutando
                      ? 'Lutando...'
                      : livre
                      ? 'Academia'
                      : 'Volte amanhã',
                  aoTocar: livre && !_lutando ? _treinar : null,
                ),
                SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Discreto(
                        'Teste: pular para amanhã',
                        livre || _lutando ? null : _pularDia,
                      ),
                      _Discreto(
                        'Recomeçar',
                        _lutando || _salvo.progresso.treinos.isEmpty
                            ? null
                            : _recomecar,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Atributos extends StatelessWidget {
  const _Atributos({required this.progresso});

  final Progresso progresso;

  @override
  Widget build(BuildContext context) {
    final meta = Progresso.xpDoNivel(progresso.nivel);
    const forte = TextStyle(fontSize: 28, height: 1, color: Cores.osso);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Nível ${progresso.nivel}', style: forte),
            Row(
              children: [
                const Halter(cor: Cores.ouro, pixel: 2),
                const SizedBox(width: 8),
                Text('Força ${progresso.forca}', style: forte),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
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
    );
  }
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
