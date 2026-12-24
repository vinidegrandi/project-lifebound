import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'atividades.dart';

enum Atributo {
  forca('força'),
  inteligencia('inteligência'),
  estamina('estamina');

  const Atributo(this.nome);

  final String nome;
}

typedef Registro = ({Atividade atividade, DateTime quando});

/// O que a pessoa acumulou, sempre calculado a partir da lista de registros.
///
/// Guardar só os registros e as escolhas permite mudar as regras depois, sem
/// precisar corrigir o que já foi salvo.
class Progresso {
  const Progresso(this.registros, {this.distribuidos = const {}});

  static const valorInicial = 5;
  static const pontosPorNivel = 3;

  final List<Registro> registros;

  /// Pontos livres que a pessoa já aplicou em cada atributo.
  final Map<Atributo, int> distribuidos;

  int get _xpTotal => registros.fold(0, (soma, r) => soma + r.atividade.xp);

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

  /// Cada registro fortalece um pouco o atributo natural da atividade.
  int valor(Atributo a) =>
      valorInicial +
      (distribuidos[a] ?? 0) +
      registros.where((r) => r.atividade.atributo == a).length;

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
      registros,
      distribuidos: {
        for (final a in Atributo.values)
          a: (distribuidos[a] ?? 0) + (pontos[a] ?? 0),
      },
    );
  }

  /// Quantas vezes a atividade já foi registrada no dia do calendário.
  int vezesNoDia(Atividade a, DateTime dia) => registros
      .where(
        (r) =>
            r.atividade == a &&
            r.quando.year == dia.year &&
            r.quando.month == dia.month &&
            r.quando.day == dia.day,
      )
      .length;

  bool podeRegistrar(Atividade a, DateTime agora) =>
      vezesNoDia(a, agora) < a.porDia;

  Progresso comRegistro(Atividade a, DateTime agora) => Progresso([
    ...registros,
    (atividade: a, quando: agora),
  ], distribuidos: distribuidos);
}

/// O que fica salvo no aparelho.
class Salvo {
  const Salvo({
    this.progresso = const Progresso([]),
    this.diasPulados = 0,
    this.nome,
    this.som = true,
  });

  final Progresso progresso;
  final bool som;

  /// Dias adiantados pelo botão de teste do protótipo.
  final int diasPulados;

  /// Nome do herói. Nulo enquanto a pessoa não escolher um.
  final String? nome;

  static const _chave = 'lifebound.v1';

  Salvo com({
    Progresso? progresso,
    int? diasPulados,
    String? nome,
    bool? som,
  }) => Salvo(
    progresso: progresso ?? this.progresso,
    diasPulados: diasPulados ?? this.diasPulados,
    nome: nome ?? this.nome,
    som: som ?? this.som,
  );

  static Future<Salvo> carregar() async {
    final texto = await SharedPreferencesAsync().getString(_chave);
    if (texto == null) return const Salvo();
    final json = jsonDecode(texto) as Map<String, dynamic>;
    // 'pontos', 'nome' e 'som' não existem no que as primeiras versões salvaram.
    final atividades = Atividade.values.asNameMap();
    final pontos = json['pontos'] as Map<String, dynamic>? ?? const {};
    return Salvo(
      progresso: Progresso(
        [
          for (final r in json['registros'] as List)
            if (atividades[r['atividade']] case final atividade?)
              (atividade: atividade, quando: DateTime.parse(r['quando'])),
        ],
        distribuidos: {
          for (final a in Atributo.values) a: pontos[a.name] as int? ?? 0,
        },
      ),
      diasPulados: json['diasPulados'] as int,
      nome: json['nome'] as String?,
      som: json['som'] as bool? ?? true,
    );
  }

  Future<void> salvar() => SharedPreferencesAsync().setString(
    _chave,
    jsonEncode({
      'registros': [
        for (final r in progresso.registros)
          {'atividade': r.atividade.name, 'quando': r.quando.toIso8601String()},
      ],
      'pontos': {
        for (final MapEntry(:key, :value) in progresso.distribuidos.entries)
          key.name: value,
      },
      'diasPulados': diasPulados,
      'nome': nome,
      'som': som,
    }),
  );
}
