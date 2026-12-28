import 'package:material_ui/material_ui.dart';

import 'ficha.dart';
import 'refugios.dart';
import 'visual.dart';

/// O que mudou no herói ao subir de nível, logo depois da luta.
class PainelNivel extends StatelessWidget {
  const PainelNivel({
    super.key,
    required this.antes,
    required this.depois,
    required this.pontosLivres,
    required this.refugio,
    required this.aoDistribuir,
    required this.aoContinuar,
  });

  static const altura = 300.0;

  final Ficha antes, depois;
  final int pontosLivres;

  /// O que se abriu com este nível, se houver.
  final Refugio? refugio;
  final VoidCallback aoDistribuir;
  final VoidCallback aoContinuar;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: duracao(context, 2000),
    // Espera a luz estourar em cena, em [Arena.celebrar], para contar.
    curve: const Interval(.5, 1, curve: Curves.easeOutCubic),
    builder: (_, k, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        Semantics(
          header: true,
          liveRegion: true,
          child: Opacity(
            opacity: k,
            alwaysIncludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Você chegou ao nível ${depois.nivel}!',
                style: Letras.titulo.copyWith(color: Cores.ouroClaro),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              _Ganho(
                Desenhos.coracao,
                Cores.estamina,
                'Vida',
                antes.vida,
                depois.vida,
                k,
              ),
              _Ganho(
                Desenhos.espada,
                Cores.forca,
                'Dano',
                antes.dano,
                depois.dano,
                k,
              ),
              if (pontosLivres > 0)
                _Linha(
                  Desenhos.estrela,
                  Cores.osso,
                  pontosLivres == 1
                      ? '1 ponto para distribuir'
                      : '$pontosLivres pontos para distribuir',
                ),
              if (refugio case final refugio?)
                _Linha(
                  Desenhos.paisagem,
                  Cores.osso,
                  'Novo refúgio: ${refugio.nome}',
                ),
            ],
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Botao(
                rotulo: 'Continuar',
                principal: pontosLivres == 0,
                aoTocar: aoContinuar,
              ),
            ),
            if (pontosLivres > 0)
              Expanded(
                child: Botao(
                  rotulo: 'Distribuir',
                  principal: true,
                  aoTocar: aoDistribuir,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    ),
  );
}

/// Um valor que sobe do que era ao que é.
class _Ganho extends StatelessWidget {
  const _Ganho(
    this.desenho,
    this.cor,
    this.nome,
    this.antes,
    this.depois,
    this.k,
  );

  final List<String> desenho;
  final Color cor;
  final String nome;
  final int antes, depois;

  /// Quanto da contagem já passou, de 0 a 1.
  final double k;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$nome $depois, ${depois - antes} a mais',
    excludeSemantics: true,
    child: _Linha(
      desenho,
      cor,
      nome,
      fim: [
        Text(
          '${antes + ((depois - antes) * k).round()}',
          style: Letras.nome.copyWith(height: 1),
        ),
        SizedBox(
          width: 62,
          child: Text(
            '+${depois - antes}',
            textAlign: TextAlign.right,
            style: Letras.nome.copyWith(
              height: 1,
              color: Cores.bom.withValues(alpha: k),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Linha extends StatelessWidget {
  const _Linha(this.desenho, this.cor, this.texto, {this.fim = const []});

  final List<String> desenho;
  final Color cor;
  final String texto;
  final List<Widget> fim;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 38,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Icone(desenho, cor: cor),
        ),
      ),
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(texto, style: Letras.nome.copyWith(height: 1)),
        ),
      ),
      ...fim,
    ],
  );
}
