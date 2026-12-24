import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// O que a pessoa acumulou, sempre calculado a partir da lista de treinos.
///
/// Guardar só os registros permite mudar as regras de XP e força depois, sem
/// precisar corrigir o que já foi salvo.
class Progresso {
  const Progresso(this.treinos);

  static const xpPorTreino = 40;
  static const forcaInicial = 5;

  /// Dia e hora de cada ida à academia.
  final List<DateTime> treinos;

  int get _xpTotal => treinos.length * xpPorTreino;

  /// XP para sair do [nivel] e chegar ao próximo.
  static int xpDoNivel(int nivel) => 50 * nivel;

  (int nivel, int xp) get _nivelEXp {
    var nivel = 1;
    var xp = _xpTotal;
    while (xp >= xpDoNivel(nivel)) {
      xp -= xpDoNivel(nivel);
      nivel++;
    }
    return (nivel, xp);
  }

  int get nivel => _nivelEXp.$1;

  /// XP já ganho dentro do nível atual.
  int get xp => _nivelEXp.$2;

  /// Um ponto por treino, mais um por nível conquistado.
  int get forca => forcaInicial + treinos.length + nivel - 1;

  /// Limite anti-trapaça: um treino por dia do calendário.
  bool podeTreinar(DateTime agora) => !treinos.any(
    (t) => t.year == agora.year && t.month == agora.month && t.day == agora.day,
  );

  Progresso comTreino(DateTime agora) => Progresso([...treinos, agora]);
}

/// O que fica salvo no aparelho.
class Salvo {
  const Salvo({this.progresso = const Progresso([]), this.diasPulados = 0});

  final Progresso progresso;

  /// Dias adiantados pelo botão de teste do protótipo.
  final int diasPulados;

  static const _chave = 'lifebound.v1';

  static Future<Salvo> carregar() async {
    final texto = await SharedPreferencesAsync().getString(_chave);
    if (texto == null) return const Salvo();
    final json = jsonDecode(texto) as Map<String, dynamic>;
    return Salvo(
      progresso: Progresso([
        for (final r in json['registros'] as List)
          if (r['atividade'] == 'academia') DateTime.parse(r['quando']),
      ]),
      diasPulados: json['diasPulados'] as int,
    );
  }

  Future<void> salvar() => SharedPreferencesAsync().setString(
    _chave,
    jsonEncode({
      'registros': [
        for (final t in progresso.treinos)
          {'atividade': 'academia', 'quando': t.toIso8601String()},
      ],
      'diasPulados': diasPulados,
    }),
  );
}
