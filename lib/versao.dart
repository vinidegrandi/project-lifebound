/// Se este jogo deixa alternar, nos ajustes, entre a versão final e a de teste,
/// que tem nível à escolha, tudo da loja, pontos e tochas sem fim, e os botões
/// de pular um dia e de recomeçar. Quem joga a versão final não tem nada disso:
/// o que foi feito está feito, e o dia perdido não volta.
///
///     flutter run -d edge --dart-define=teste=true
const versaoDeTeste = bool.fromEnvironment('teste');
