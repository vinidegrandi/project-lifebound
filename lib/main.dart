import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'carregamento.dart';
import 'jogo.dart';
import 'orientacao.dart';
import 'progresso.dart';
import 'recuperacao.dart';
import 'versao.dart';
import 'visual.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await _abrir();
}

Future<void> _abrir() async {
  Salvo salvo;
  try {
    final teste = versaoDeTeste && await Salvo.estavaEmTeste()
        ? await Salvo.carregarTeste()
        : null;
    salvo = teste ?? await Salvo.carregar();
  } on ProgressoDanificado {
    encerrarCarregamento();
    return runApp(
      _Aplicativo(
        tela: Recuperacao(
          aoTentar: _abrir,
          aoComecar: () => runApp(const LifeboundApp(salvo: Salvo())),
        ),
      ),
    );
  }
  // Quem pulou dias na versão de teste não teria como voltar na final.
  if (!salvo.teste && salvo.diasPulados > 0) {
    salvo = salvo.semDiasPulados(DateTime.now());
  }
  runApp(LifeboundApp(salvo: salvo));
}

class LifeboundApp extends StatelessWidget {
  const LifeboundApp({
    super.key,
    required this.salvo,
    this.daOutraVersao,
    this.comAbertura = true,
  });

  final Salvo salvo;

  /// Ver [Jogo.daOutraVersao].
  final Salvo? daOutraVersao;

  /// Ver [Jogo.comAbertura].
  final bool comAbertura;

  @override
  Widget build(BuildContext context) => _Aplicativo(
    tela: Jogo(
      salvo: salvo,
      daOutraVersao: daOutraVersao,
      comAbertura: comAbertura,
    ),
  );
}

class _Aplicativo extends StatelessWidget {
  const _Aplicativo({required this.tela});

  final Widget tela;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Strivebound',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Jersey',
      scaffoldBackgroundColor: Cores.noite,
    ),
    builder: (_, navegador) => SempreEmPe(child: navegador!),
    home: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: tela,
        ),
      ),
    ),
  );
}
