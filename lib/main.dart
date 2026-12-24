import 'package:material_ui/material_ui.dart';

import 'jogo.dart';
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
          child: Jogo(salvo: salvo),
        ),
      ),
    ),
  );
}
