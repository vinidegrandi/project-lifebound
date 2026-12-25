import 'package:lifebound/atividades.dart';
import 'package:lifebound/avatar.dart';
import 'package:lifebound/equipamento.dart';
import 'package:lifebound/main.dart';
import 'package:lifebound/progresso.dart';
import 'package:lifebound/rotina.dart';
import 'package:material_ui/material_ui.dart';

/// O jogo de verdade, para mostrar antes de publicar: já passou do formulário,
/// tem todas as armas e roupas e várias lutas abertas todos os dias.
///
///     flutter build web --release -t tool/previa.dart
///
/// Para abrir com outra classe, some `--dart-define=classe=samurai`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final salvo = await Salvo.carregar();
  runApp(LifeboundApp(salvo: salvo.rotina == null ? _pronto() : salvo));
}

const _classe = String.fromEnvironment('classe', defaultValue: 'guerreiro');

Salvo _pronto() {
  final agora = DateTime.now();
  final hoje = DateTime(agora.year, agora.month, agora.day);
  const agenda = Agenda(todosOsDias);
  final rotina = Rotina(
    desde: hoje,
    ocupacao: Ocupacao.trabalho,
    empregos: const [
      (nome: 'Escritório', atributo: Atributo.inteligencia, agenda: agenda),
    ],
    treino: Treino.misto,
    agendaDoTreino: agenda,
    esportes: const [
      (nome: 'Vôlei', atributo: Atributo.destreza, agenda: agenda),
    ],
    estudos: const {Estudo.lingua: agenda},
    habitos: const {Atividade.leitura, Atividade.alimentacao, Atividade.sono},
  );
  const treinos = [Atividade.academia, Atividade.corrida, Atividade.leitura];
  return Salvo(
    nome: 'Herói',
    rotina: rotina,
    avatar: Avatar(classe: Classe.values.byName(_classe)),
    progresso: Progresso(
      [
        for (var i = 0; i < 60; i++)
          (
            atividade: treinos[i % treinos.length],
            quando: hoje.subtract(Duration(days: 21 - i ~/ 3)),
            tarefa: treinos[i % treinos.length].name,
            atributo: null,
          ),
      ],
      compras: [
        for (final arma in Arma.values) (item: arma.id, preco: 0),
        for (final conjunto in Conjunto.values)
          for (final vaga in Vaga.values)
            if (vaga != Vaga.arma) (item: Peca(conjunto, vaga).id, preco: 0),
      ],
    ),
  );
}
