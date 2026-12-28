import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/expedicao.dart';
import 'package:lifebound/main.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/rotina.dart';
import 'package:material_ui/material_ui.dart';

/// O jogo de verdade, para mostrar antes de publicar: já passou do formulário e
/// abre na versão de teste. Na final, tem três tochas, várias lutas abertas e o
/// boss esperando hoje. A primeira luta sobe de nível, e a da leitura é contra um
/// monstro raro. Recomeça sempre do mesmo ponto.
///
///     flutter build web --release -t tool/previa.dart --dart-define=teste=true
///
/// Para abrir com outra classe, some `--dart-define=classe=samurai`, e para
/// abrir na versão final, `--dart-define=final=true`. O endereço também escolhe:
/// `?classe=samurai&nivel=25` abre a versão de teste no último refúgio dele, e
/// `?perfil=aposentado`, a rotina de quem não trabalha.
/// `--dart-define=nivel=25` escolhe o nível sem depender do endereço.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final jogo = progressoDaPrevia(tempoDoJogo(DateTime.now()));
  final deTeste = jogo.progresso.paraTeste;
  final teste = jogo.com(
    progresso: _nivel == null
        ? deTeste
        : _distribuido(deTeste.comNivel(_nivel!, jogo.rotina)),
  );
  runApp(
    const bool.fromEnvironment('final')
        ? LifeboundApp(salvo: jogo, daOutraVersao: teste)
        : LifeboundApp(salvo: teste, daOutraVersao: jogo),
  );
}

final _classe =
    Uri.base.queryParameters['classe'] ??
    const String.fromEnvironment('classe', defaultValue: 'guerreiro');

final _aposentado = Uri.base.queryParameters['perfil'] == 'aposentado';

/// Só na versão de teste. Sem ele, vale o das três semanas de jogo.
final _nivel = int.tryParse(
  Uri.base.queryParameters['nivel'] ?? const String.fromEnvironment('nivel'),
);

/// Três semanas de jogo, a última sem nenhuma falta. Hoje é a revanche contra o
/// boss do mês. Os outros já foram vencidos.
///
/// O boss vem daqui a [bossEm] dias, e zero é hoje.
Salvo progressoDaPrevia(DateTime agora, {int bossEm = 0, bool? aposentado}) {
  final semTrabalho = aposentado ?? _aposentado;
  final boss = Boss.doMes(agora);
  DateTime dia(int n) => DateTime(agora.year, agora.month, agora.day + n, 12);
  // A folga da semana são dois dias, a partir da chegada do boss.
  final trabalho = Agenda({
    for (var n = 2; n < 7; n++) dia(bossEm + n).weekday,
  });
  const sempre = Agenda(todosOsDias);
  final rotina = Rotina(
    desde: dia(-21),
    ocupacao: semTrabalho ? Ocupacao.aposentado : Ocupacao.trabalho,
    empregos: [
      if (!semTrabalho)
        (nome: 'Escritório', atributo: Atributo.inteligencia, agenda: trabalho),
    ],
    afazeres: [
      if (semTrabalho) ...[
        (nome: 'Horta ou jardim', atributo: Atributo.forca, agenda: sempre),
        (
          nome: 'Artesanato ou costura',
          atributo: Atributo.destreza,
          agenda: sempre,
        ),
      ],
    ],
    treino: Treino.misto,
    agendaDoTreino: sempre,
    esportes: const [
      (nome: 'Vôlei', atributo: Atributo.destreza, agenda: sempre),
    ],
    habitos: const {Atividade.leitura},
  );
  var progresso = const Progresso([]);
  for (var n = -21; n < 0; n++) {
    for (final t in rotina.tarefas) {
      final semana = Semana(t, progresso.registros, rotina.desde, dia(n));
      if (semana.situacao == Situacao.aberta) {
        progresso = progresso.comRegistro(t, dia(n));
      }
    }
  }
  progresso = _quaseSubindo(progresso, rotina);
  progresso = _distribuido(progresso);
  // Veste o que daria para comprar até aqui.
  final avatar = Avatar(classe: Classe.values.byName(_classe));
  final compras = [
    for (final vaga in const [Vaga.arma, Vaga.cabeca, Vaga.torso, Vaga.pernas])
      itensDaLoja(avatar.classe, vaga)[1],
  ];
  var equipamento = avatar.equipamento;
  for (final item in compras) {
    equipamento = equipamento.com(item);
  }
  final semBoss = Salvo(rotina: rotina, progresso: progresso);
  final forca = forcaDoBoss(semBoss, Visita(dia(bossEm), dia(bossEm + 1)));
  Duelo duelo(Boss b, int n, {required bool venceu, Vaga? peca}) => (
    boss: b,
    quando: dia(n),
    forca: forca,
    venceu: venceu,
    sobra: venceu ? 0 : 25,
    peca: peca,
  );
  return Salvo(
    nome: 'Herói',
    rotina: rotina,
    avatar: avatar.vestindo(equipamento),
    progresso: Progresso(
      progresso.registros,
      distribuidos: progresso.distribuidos,
      compras: [for (final item in compras) (item: item.id, preco: item.preco)],
      duelos: [
        // Uma armadura completa, uma pela metade e uma com só uma peça.
        for (final (i, b) in Boss.values.where((b) => b != boss).indexed)
          for (final (n, peca) in Peca.doBoss(
            b,
          ).take(const [4, 2, 1][i]).indexed)
            duelo(b, -90 + 4 * n + i, venceu: true, peca: peca.vaga),
        duelo(boss, bossEm - 7, venceu: false),
      ],
      // Falta uma chave para a primeira arma do Carcereiro.
      jornadas: [
        for (var n = 1; n < Arma.chaves; n++)
          for (final fim in const [Fim.venceu, Fim.caiu])
            Jornada(quando: dia(-60 - n), sala: 10, fim: fim),
      ],
    ),
  );
}

/// Com todos os pontos livres repartidos entre o que a maioria das classes usa.
Progresso _distribuido(Progresso p) {
  final livres = p.pontosLivres;
  return p.comPontos({
    Atributo.forca: livres ~/ 3,
    Atributo.destreza: livres ~/ 3,
    Atributo.estamina: livres - 2 * (livres ~/ 3),
  });
}

/// Tira os registros mais antigos até a leitura chegar a um monstro raro e
/// qualquer luta de hoje dar o nível seguinte.
Progresso _quaseSubindo(Progresso p, Rotina rotina) {
  Progresso sem(Registro r) => Progresso([...p.registros]..remove(r));
  final leitura = rotina.tarefas.firstWhere(
    (t) => t.atividade == Atividade.leitura,
  );
  bool deLeitura(Registro r) => r.tarefa == leitura.id;
  while (!leitura.encontro(p.registros.where(deLeitura).length).raro) {
    p = sem(p.registros.firstWhere(deLeitura));
  }
  while (p.comRegistro(leitura, DateTime.now()).nivel == p.nivel) {
    p = sem(p.registros.firstWhere((r) => !deLeitura(r)));
  }
  return p;
}
