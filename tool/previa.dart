import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/boss.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/main.dart';
import 'package:lifebound/orientacao.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/rotina.dart';
import 'package:lifebound/visual.dart';
import 'package:material_ui/material_ui.dart';

/// O jogo de verdade, para mostrar antes de publicar: já passou do formulário,
/// tem todas as armas e roupas, várias lutas abertas todos os dias, três tochas
/// para a expedição e o boss esperando hoje. Recomeça sempre do mesmo ponto, então abrir de novo dá outra
/// tentativa. No alto, dá para trocar de boss.
///
///     flutter build web --release -t tool/previa.dart --dart-define=teste=true
///
/// Para abrir com outra classe, some `--dart-define=classe=samurai`.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SempreEmPe(child: const Previa()));
}

const _classe = String.fromEnvironment('classe', defaultValue: 'guerreiro');

/// O jogo com uma faixa no alto, para escolher o boss e enfrentar de novo.
class Previa extends StatefulWidget {
  const Previa({super.key});

  @override
  State<Previa> createState() => _PreviaState();
}

class _PreviaState extends State<Previa> {
  var _boss = Boss.values.first;
  var _salvo = progressoDaPrevia(
    tempoDoJogo(DateTime.now()),
    boss: Boss.values.first,
  );
  int _vez = 0;

  Future<void> _trocar(Boss boss) async {
    var salvo = progressoDaPrevia(tempoDoJogo(DateTime.now()), boss: boss);
    try {
      // O herói continua como a pessoa deixou.
      salvo = salvo.com(avatar: (await Salvo.carregar()).avatar);
    } on Object {
      // Sem onde guardar, ele volta ao do começo.
    }
    setState(() {
      _boss = boss;
      _salvo = salvo;
      _vez++;
    });
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: Cores.noite,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  for (final b in Boss.values)
                    Apertavel(
                      rotulo: b.nome,
                      marcado: b == _boss,
                      exclusivo: true,
                      aoTocar: () => _trocar(b),
                      construir: (_) => Container(
                        width: 60,
                        height: 46,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: b == _boss
                              ? const Color(0xFF6E2432)
                              : Cores.painel,
                          border: Border.all(
                            color: b == _boss ? Cores.ouro : Cores.borda,
                            width: 2,
                          ),
                        ),
                        child: Image.asset(
                          'assets/images/${b.rosto}',
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: LifeboundApp(key: ValueKey(_vez), salvo: _salvo),
          ),
        ],
      ),
    ),
  );
}

/// Três semanas de jogo, a última sem nenhuma falta. Hoje é a revanche contra o
/// [boss], ou o do mês. Os outros já foram vencidos.
Salvo progressoDaPrevia(DateTime agora, {Boss? boss}) {
  DateTime dia(int n) => DateTime(agora.year, agora.month, agora.day + n, 12);
  // Hoje e amanhã são a folga da semana.
  final trabalho = Agenda({for (var n = 2; n < 7; n++) dia(n).weekday});
  const sempre = Agenda(todosOsDias);
  final rotina = Rotina(
    desde: dia(-21),
    ocupacao: Ocupacao.trabalho,
    empregos: [
      (nome: 'Escritório', atributo: Atributo.inteligencia, agenda: trabalho),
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
  final livres = progresso.pontosLivres;
  progresso = progresso.comPontos({
    Atributo.forca: livres ~/ 3,
    Atributo.destreza: livres ~/ 3,
    Atributo.estamina: livres - 2 * (livres ~/ 3),
  });
  // Veste o que daria para comprar até aqui. O resto é só para provar.
  final avatar = Avatar(classe: Classe.values.byName(_classe));
  final roupas = [
    for (final vaga in const [Vaga.cabeca, Vaga.torso, Vaga.pernas])
      itensDaLoja(avatar.classe, vaga)[1],
  ];
  var equipamento = avatar.equipamento.com(
    itensDaLoja(avatar.classe, Vaga.arma)[1],
  );
  for (final item in roupas) {
    equipamento = equipamento.com(item);
  }
  final semBoss = Salvo(rotina: rotina, progresso: progresso);
  final forca = forcaDoBoss(semBoss, Visita(dia(0), dia(1)));
  Duelo duelo(Boss b, int n, {required bool venceu}) => (
    boss: b,
    quando: dia(n),
    forca: forca,
    venceu: venceu,
    sobra: venceu ? 0 : 25,
  );
  return Salvo(
    nome: 'Herói',
    rotina: rotina,
    avatar: avatar.vestindo(equipamento),
    progresso: Progresso(
      progresso.registros,
      distribuidos: progresso.distribuidos,
      compras: [
        for (final c in Classe.values)
          for (final vaga in Vaga.values)
            for (final item in itensDaLoja(c, vaga)) (item: item.id, preco: 0),
      ],
      duelos: [
        if (boss != null) ...[
          for (final b in Boss.values)
            if (b != boss) duelo(b, -60 + b.index * 7, venceu: true),
          duelo(boss, -7, venceu: false),
        ],
      ],
    ),
  );
}
