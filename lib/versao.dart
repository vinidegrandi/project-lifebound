/// Se esta é a versão de teste, com os atalhos dos ajustes: pular um dia e
/// recomeçar. Quem joga a versão final não tem nenhum dos dois: o que foi feito
/// está feito, e o dia perdido não volta.
///
///     flutter run -d edge --dart-define=teste=true
const versaoDeTeste = bool.fromEnvironment('teste');
