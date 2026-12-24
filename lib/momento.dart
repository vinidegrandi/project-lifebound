/// Parte do dia que o cenário mostra, pelo relógio do celular.
/// A ordem é a dos quadros em cada PNG de cenário.
enum Momento {
  amanhecer(5),
  dia(8),
  entardecer(16),
  noite(18);

  const Momento(this.hora);

  /// Hora em que começa.
  final int hora;

  /// Antes do amanhecer ainda é a noite do dia anterior.
  static Momento de(DateTime quando) =>
      values.lastWhere((m) => m.hora <= quando.hour, orElse: () => noite);
}
