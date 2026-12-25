import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/main.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/rotina.dart';
import 'package:material_ui/material_ui.dart';

/// O jogo de verdade, para mostrar antes de publicar: já passou do formulário,
/// tem todas as armas e roupas, várias lutas abertas todos os dias e o boss
/// esperando hoje. Recomeça sempre do mesmo ponto, então abrir de novo dá outra
/// tentativa.
///
///     flutter build web --release -t tool/previa.dart
///
/// Para abrir com outra classe, some `--dart-define=classe=samurai`.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(LifeboundApp(salvo: progressoDaPrevia(DateTime.now())));
}

const _classe = String.fromEnvironment('classe', defaultValue: 'guerreiro');

/// Três semanas de jogo, a última sem nenhuma falta.
Salvo progressoDaPrevia(DateTime agora) {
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
    ),
  );
}
