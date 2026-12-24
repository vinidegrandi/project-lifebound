import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

enum Atributo { forca, inteligencia, estamina }

/// O que a pessoa acumulou, sempre calculado a partir da lista de treinos.
///
/// Guardar só os registros e as escolhas permite mudar as regras depois, sem
/// precisar corrigir o que já foi salvo.
class Progresso {
  const Progresso(this.treinos, {this.distribuidos = const {}});

  static const xpPorTreino = 40;
  static const valorInicial = 5;
  static const pontosPorNivel = 3;

  /// Dia e hora de cada ida à academia.
  final List<DateTime> treinos;

  /// Pontos livres que a pessoa já aplicou em cada atributo.
  final Map<Atributo, int> distribuidos;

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

  /// Cada treino fortalece um pouco a força, o atributo natural da academia.
  int valor(Atributo a) =>
      valorInicial +
      (distribuidos[a] ?? 0) +
      (a == Atributo.forca ? treinos.length : 0);

  /// Pontos ganhos ao subir de nível que ainda não foram aplicados.
  int get pontosLivres => max(
    0,
    pontosPorNivel * (nivel - 1) -
        distribuidos.values.fold(0, (soma, n) => soma + n),
  );

  /// Aplica [pontos], ou não muda nada se passarem dos pontos livres.
  Progresso comPontos(Map<Atributo, int> pontos) {
    final total = pontos.values.fold(0, (soma, n) => soma + n);
    if (total > pontosLivres) return this;
    return Progresso(
      treinos,
      distribuidos: {
        for (final a in Atributo.values)
          a: (distribuidos[a] ?? 0) + (pontos[a] ?? 0),
      },
    );
  }

  /// Limite anti-trapaça: um treino por dia do calendário.
  bool podeTreinar(DateTime agora) => !treinos.any(
    (t) => t.year == agora.year && t.month == agora.month && t.day == agora.day,
  );

  Progresso comTreino(DateTime agora) =>
      Progresso([...treinos, agora], distribuidos: distribuidos);
}

/// O que fica salvo no aparelho.
class Salvo {
  const Salvo({
    this.progresso = const Progresso([]),
    this.diasPulados = 0,
    this.nome,
  });

  final Progresso progresso;

  /// Dias adiantados pelo botão de teste do protótipo.
  final int diasPulados;

  /// Nome do herói. Nulo enquanto a pessoa não escolher um.
  final String? nome;

  static const _chave = 'lifebound.v1';

  Salvo com({Progresso? progresso, int? diasPulados, String? nome}) => Salvo(
    progresso: progresso ?? this.progresso,
    diasPulados: diasPulados ?? this.diasPulados,
    nome: nome ?? this.nome,
  );

  static Future<Salvo> carregar() async {
    final texto = await SharedPreferencesAsync().getString(_chave);
    if (texto == null) return const Salvo();
    final json = jsonDecode(texto) as Map<String, dynamic>;
    // 'pontos' e 'nome' não existem no que a primeira versão salvou.
    final pontos = json['pontos'] as Map<String, dynamic>? ?? const {};
    return Salvo(
      progresso: Progresso(
        [
          for (final r in json['registros'] as List)
            if (r['atividade'] == 'academia') DateTime.parse(r['quando']),
        ],
        distribuidos: {
          for (final a in Atributo.values) a: pontos[a.name] as int? ?? 0,
        },
      ),
      diasPulados: json['diasPulados'] as int,
      nome: json['nome'] as String?,
    );
  }

  Future<void> salvar() => SharedPreferencesAsync().setString(
    _chave,
    jsonEncode({
      'registros': [
        for (final t in progresso.treinos)
          {'atividade': 'academia', 'quando': t.toIso8601String()},
      ],
      'pontos': {
        for (final MapEntry(:key, :value) in progresso.distribuidos.entries)
          key.name: value,
      },
      'diasPulados': diasPulados,
      'nome': nome,
    }),
  );
}
