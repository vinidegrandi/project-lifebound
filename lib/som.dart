import 'som_mudo.dart' if (dart.library.js_interop) 'som_web.dart';

enum Efeito {
  golpe,
  corte,
  corteForte('corte_forte'),
  pancada,
  queda,
  rugido,
  gosma,
  papel,
  madeira,
  mastigar,
  fantasma,
  vitoria,
  nivel,
  toque,
  abrir,
  confirmar,
  faca,
  comer,
  graveto,
  amolar,

  // Sintetizados por tool/gerar_efeitos.py
  vento,
  estrondo,
  carga,
  sino,
  trovao,
  gelo,
  labareda,
  magia,
  corda;

  const Efeito([this._arquivo]);

  final String? _arquivo;
  String get arquivo => 'assets/sons/${_arquivo ?? name}.mp3';
}

/// Um som que se repete. [miolo] é a duração, em segundos, do trecho que se
/// repete: as músicas de tool/gerar_musica.py têm meio segundo a mais de cada
/// lado, para a emenda não ser ouvida, e a fogueira some no fim do arquivo.
typedef Camada = ({String nome, double volume, double miolo});

/// Sons contínuos de cada lugar do jogo.
enum Trilha {
  refugio([
    (nome: 'musica_refugio', volume: .4, miolo: 72),
    (nome: 'fogueira', volume: .22, miolo: 14),
  ]),
  luta([(nome: 'musica_luta', volume: .36, miolo: 160 / 3)]);

  const Trilha(this.camadas);

  final List<Camada> camadas;
}

/// Toca música e efeitos. Hoje só existe a versão web; fora dela, fica mudo.
abstract class Som {
  static final Som jogo = criarSom();

  /// Carrega os arquivos em segundo plano.
  void preparar();
  void tocar(Efeito efeito, {double volume = 1, double velocidade = 1});

  /// Troca o som de fundo com uma transição suave.
  void trilha(Trilha trilha);
  void ligar(bool ligado);
}
