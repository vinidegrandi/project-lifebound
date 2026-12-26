import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'boss.dart';
import 'pecas.dart';
import 'progresso.dart';
import 'rotina.dart';
import 'visual.dart';

/// A troca entre a versão final e a de teste e, na de teste, o que ajuda a
/// chegar logo ao que se quer ver.
class PainelAjustes extends StatelessWidget {
  const PainelAjustes({
    super.key,
    required this.teste,
    required this.aoTrocarDeVersao,
    required this.nivel,
    required this.aoMudarDeNivel,
    required this.boss,
    required this.aoEscolherBoss,
    required this.agora,
    required this.aoPularDia,
    this.diasPulados = 0,
    required this.aoVoltarParaHoje,
    required this.aoRecomecar,
    required this.aoVoltar,
  });

  /// Deixa à mostra um pedaço do refúgio. O que não couber rola.
  static double altura(
    double tela, {
    required bool teste,
    int diasPulados = 0,
  }) => min(teste ? (diasPulados == 0 ? 560 : 638) : 236, tela * .66);

  final bool teste;
  final ValueChanged<bool> aoTrocarDeVersao;
  final int nivel;
  final ValueChanged<int> aoMudarDeNivel;

  /// O boss que está esperando.
  final Boss boss;
  final ValueChanged<Boss> aoEscolherBoss;

  /// O dia do jogo, que o botão de teste adianta.
  final DateTime agora;
  final VoidCallback aoPularDia;

  /// Quantos dias o jogo está à frente do celular.
  final int diasPulados;
  final VoidCallback aoVoltarParaHoje;

  /// Nulo quando ainda não há o que apagar.
  final VoidCallback? aoRecomecar;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Cabecalho(lugar: 'Ajustes', aoVoltar: aoVoltar),
      const SizedBox(height: 10),
      Fileira(
        opcoes: const [false, true],
        nome: (t) => t ? 'Versão de teste' : 'Versão final',
        atual: teste,
        aoEscolher: aoTrocarDeVersao,
      ),
      const SizedBox(height: 10),
      if (teste)
        Expanded(
          child: Rolavel(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _atalhos(),
              ),
            ),
          ),
        )
      else
        Text(
          'O jogo de verdade, com o seu progresso. A versão de teste é uma '
          'cópia à parte: nada do que você faz nela muda este aqui.',
          style: Letras.texto,
        ),
    ],
  );

  List<Widget> _atalhos() => [
    Text(
      'Tudo da loja é seu, e os pontos e as tochas não acabam. O jogo final '
      'não muda.',
      style: Letras.texto,
    ),
    const SizedBox(height: 10),
    const Separador(),
    _Linha(
      nome: 'Nível',
      descricao: 'Depois, ponha mais pontos nos atributos.',
      lado: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BotaoDeIcone(
            rotulo: 'Descer um nível',
            desenho: Desenhos.menos,
            velocidade: .9,
            repete: true,
            aoTocar: nivel > 1 ? () => aoMudarDeNivel(nivel - 1) : null,
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$nivel',
              textAlign: TextAlign.center,
              style: Letras.titulo.copyWith(height: 1),
            ),
          ),
          BotaoDeIcone(
            rotulo: 'Subir um nível',
            desenho: Desenhos.mais,
            velocidade: 1.2,
            repete: true,
            aoTocar: nivel < Progresso.nivelMaximoDeTeste
                ? () => aoMudarDeNivel(nivel + 1)
                : null,
          ),
        ],
      ),
    ),
    const Separador(),
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: [
          Text('Boss', style: Letras.nome),
          Text('${boss.nome} espera no refúgio.', style: Letras.texto),
          const SizedBox(height: 5),
          Row(
            spacing: 2 * umPixel,
            children: [
              for (final b in Boss.values)
                Expanded(
                  child: Ladrilho(
                    rotulo: b.nome,
                    marcado: b == boss,
                    exclusivo: true,
                    aoTocar: () => aoEscolherBoss(b),
                    padding: const EdgeInsets.all(2 * umPixel),
                    child: Image.asset(
                      'assets/images/${b.rosto}',
                      height: 60,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.none,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
    const Separador(),
    _Linha(
      nome: 'Pular um dia',
      descricao:
          'No jogo, hoje é ${diasLongos[agora.weekday - 1]}, '
          '${'${agora.day}'.padLeft(2, '0')}/'
          '${'${agora.month}'.padLeft(2, '0')}.',
      lado: _Acao('Pular', aoTocar: aoPularDia),
    ),
    if (diasPulados > 0) ...[
      const Separador(),
      _Linha(
        nome: 'Voltar para hoje',
        descricao:
            'O jogo está $diasPulados '
            '${diasPulados == 1 ? 'dia' : 'dias'} à frente. '
            'Você não perde nada.',
        lado: _Acao('Voltar', aoTocar: aoVoltarParaHoje),
      ),
    ],
    const Separador(),
    _Linha(
      nome: 'Recomeçar',
      descricao: aoRecomecar == null
          ? 'Ainda não há registros.'
          : 'Apaga só a versão de teste.',
      lado: _Acao('Apagar', perigosa: true, aoTocar: aoRecomecar),
    ),
  ];
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.nome,
    required this.descricao,
    required this.lado,
  });

  final String nome;
  final String descricao;
  final Widget lado;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(nome, style: Letras.nome),
              Text(descricao, style: Letras.texto),
            ],
          ),
        ),
        lado,
      ],
    ),
  );
}

class _Acao extends StatelessWidget {
  const _Acao(this.nome, {required this.aoTocar, this.perigosa = false});

  final String nome;
  final VoidCallback? aoTocar;
  final bool perigosa;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 104,
    child: Botao(rotulo: nome, perigoso: perigosa, aoTocar: aoTocar),
  );
}
