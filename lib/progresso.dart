import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'atividades.dart';
import 'avatar.dart';
import 'rotina.dart';

enum Atributo {
  forca('força'),
  inteligencia('inteligência'),
  estamina('estamina');

  const Atributo(this.nome);

  final String nome;
}

/// Um registro guarda a [Tarefa.id] e o atributo próprio dela, porque o emprego
/// e os esportes da pessoa podem mudar depois.
typedef Registro = ({
  Atividade atividade,
  DateTime quando,
  String tarefa,
  Atributo? atributo,
});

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

  /// Cada registro fortalece um pouco o atributo da atividade.
  int valor(Atributo a) => registros.fold(
    valorInicial + (distribuidos[a] ?? 0),
    (soma, r) => soma + (r.atividade.pontosEm(r.atributo)[a] ?? 0),
  );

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

  Progresso comRegistro(Tarefa t, DateTime agora) => Progresso([
    ...registros,
    (atividade: t.atividade, quando: agora, tarefa: t.id, atributo: t.atributo),
  ], distribuidos: distribuidos);
}

/// O que fica salvo no aparelho.
class Salvo {
  const Salvo({
    this.progresso = const Progresso([]),
    this.diasPulados = 0,
    this.nome,
    this.rotina,
    this.som = true,
    this.avatar,
  });

  final Progresso progresso;
  final bool som;

  /// Dias adiantados pelo botão de teste do protótipo.
  final int diasPulados;

  /// Nome do herói. Nulo enquanto a pessoa não escolher um.
  final String? nome;

  /// Nula enquanto a pessoa não preencher o formulário.
  final Rotina? rotina;

  /// Nulo enquanto a pessoa não criar o herói.
  final Avatar? avatar;

  static const _chave = 'lifebound.v1';

  Salvo com({
    Progresso? progresso,
    int? diasPulados,
    String? nome,
    Rotina? rotina,
    bool? som,
    Avatar? avatar,
  }) => Salvo(
    progresso: progresso ?? this.progresso,
    diasPulados: diasPulados ?? this.diasPulados,
    nome: nome ?? this.nome,
    rotina: rotina ?? this.rotina,
    som: som ?? this.som,
    avatar: avatar ?? this.avatar,
  );

  static Future<Salvo> carregar() async {
    final texto = await SharedPreferencesAsync().getString(_chave);
    if (texto == null) return const Salvo();
    final json = jsonDecode(texto) as Map<String, dynamic>;
    // 'pontos', 'nome', 'som', 'rotina' e 'avatar' não existem no que as primeiras versões
    // salvaram, nem 'tarefa' e 'atributo' nos registros delas.
    final atividades = Atividade.values.asNameMap();
    final atributos = Atributo.values.asNameMap();
    final pontos = json['pontos'] as Map<String, dynamic>? ?? const {};
    return Salvo(
      progresso: Progresso(
        [
          for (final r in json['registros'] as List)
            if (atividades[r['atividade']] case final atividade?)
              (
                atividade: atividade,
                quando: DateTime.parse(r['quando']),
                tarefa: r['tarefa'] as String? ?? atividade.name,
                atributo: atributos[r['atributo']],
              ),
        ],
        distribuidos: {
          for (final a in Atributo.values) a: pontos[a.name] as int? ?? 0,
        },
      ),
      diasPulados: json['diasPulados'] as int,
      nome: json['nome'] as String?,
      rotina: switch (json['rotina']) {
        final Map<String, dynamic> rotina => Rotina.deJson(rotina),
        _ => null,
      },
      som: json['som'] as bool? ?? true,
      avatar: switch (json['avatar']) {
        final Map<String, dynamic> avatar => Avatar.deJson(avatar),
        _ => null,
      },
    );
  }

  Future<void> salvar() => SharedPreferencesAsync().setString(
    _chave,
    jsonEncode({
      'registros': [
        for (final r in progresso.registros)
          {
            'atividade': r.atividade.name,
            'quando': r.quando.toIso8601String(),
            'tarefa': r.tarefa,
            if (r.atributo != null) 'atributo': r.atributo!.name,
          },
      ],
      'pontos': {
        for (final MapEntry(:key, :value) in progresso.distribuidos.entries)
          key.name: value,
      },
      'diasPulados': diasPulados,
      'nome': nome,
      'rotina': rotina?.paraJson(),
      'som': som,
      'avatar': avatar?.paraJson(),
    }),
  );
}
