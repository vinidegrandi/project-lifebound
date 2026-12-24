import 'som.dart';

Som criarSom() => _SomMudo();

class _SomMudo implements Som {
  @override
  void preparar() {}

  @override
  void tocar(Efeito efeito, {double volume = 1, double velocidade = 1}) {}

  @override
  void trilha(Trilha trilha) {}

  @override
  void ligar(bool ligado) {}
}
