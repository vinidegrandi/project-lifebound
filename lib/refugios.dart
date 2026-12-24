/// Cenários do hub. Um novo se abre em certos níveis.
enum Refugio {
  ruinas('Santuário em Ruínas', 1),
  clareira('Clareira', 4),
  taverna('Taverna', 8),
  castelo('Salão do Castelo', 13);

  const Refugio(this.nome, this.nivel);

  final String nome;

  /// Nível em que ele se abre.
  final int nivel;

  String get arquivo => 'refugio_$name.png';

  static Refugio doNivel(int nivel) =>
      values.lastWhere((r) => r.nivel <= nivel);

  /// O próximo a se abrir, ou nulo quando todos já se abriram.
  static Refugio? depoisDoNivel(int nivel) =>
      values.where((r) => r.nivel > nivel).firstOrNull;
}
