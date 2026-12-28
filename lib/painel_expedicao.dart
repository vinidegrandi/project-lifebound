import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/flame.dart';
import 'package:material_ui/material_ui.dart';

import 'atividades.dart';
import 'expedicao.dart';
import 'pecas.dart';
import 'visual.dart';

/// Os raros são violeta: o mesmo desenho do monstro, com outra luz. Os chefes têm
/// o seu próprio desenho.
List<double>? coresDoPorte(Porte porte) => switch (porte) {
  Porte.comum || Porte.chefe => null,
  Porte.raro => _luz(.72, .95, .72, 1.75),
};

/// Troca [quanto] da cor de cada ponto por um tom só, conforme o brilho dele.
List<double> _luz(double quanto, double r, double g, double b) {
  List<double> linha(int canal, double tom) => [
    for (final (i, peso) in const [.3, .59, .11].indexed)
      (i == canal ? 1 - quanto : 0) + quanto * peso * tom,
    0,
    0,
  ];
  return [
    ...linha(0, r),
    ...linha(1, g),
    ...linha(2, b),
    ...const [0, 0, 0, 1, 0],
  ];
}

Color corDoPorte(Porte porte) => switch (porte) {
  Porte.raro => const Color(0xFFB79BFF),
  Porte.chefe => Cores.bronze,
  Porte.comum => Cores.osso,
};

List<String> desenhoDaBencao(Bencao b) => switch (b) {
  Bencao.fio => Desenhos.espada,
  Bencao.passo => Desenhos.bota,
  Bencao.olho => Desenhos.olho,
  Bencao.pedra => Desenhos.escudo,
  Bencao.urso => Desenhos.coracao,
  Bencao.furia => Desenhos.espadas,
  Bencao.emboscada => Desenhos.punhal,
  Bencao.mestre => Desenhos.estrela,
  Bencao.folego => Desenhos.sopro,
  Bencao.ultima => Desenhos.ampulheta,
  Bencao.casca => Desenhos.elmo,
  Bencao.cacador => Desenhos.alvo,
  Bencao.vigilia => Desenhos.lua,
  Bencao.brasa => Desenhos.chama,
  Bencao.bolsa => Desenhos.bolsa,
};

/// Cada bênção tem a cor do que ela melhora.
Color corDaBencao(Bencao b) => switch (b) {
  Bencao.fio || Bencao.furia || Bencao.mestre || Bencao.cacador => Cores.bronze,
  Bencao.passo || Bencao.emboscada => Cores.destreza,
  Bencao.olho || Bencao.pedra || Bencao.casca => Cores.inteligencia,
  Bencao.urso ||
  Bencao.folego ||
  Bencao.ultima ||
  Bencao.vigilia => Cores.estamina,
  Bencao.brasa || Bencao.bolsa => Cores.ouroClaro,
};

Color corDoRisco(Risco r) =>
    const [Cores.bom, Cores.ouroClaro, Cores.perigo, Color(0xFFFF5F5F)][r.grau];

/// O que dá para ver pelo vão de uma porta.
class _Vao extends StatefulWidget {
  const _Vao(this.porta);

  final Porta porta;

  static const altura = 88.0;

  @override
  State<_Vao> createState() => _VaoState();
}

class _VaoState extends State<_Vao> {
  ui.Image? _imagem;

  String get _arquivo => switch (widget.porta) {
    PortaDeMonstro(:final monstro) => monstro.arquivo,
    PortaDaFogueira() => 'fogueira.png',
    PortaDeEvento(:final evento) => 'sala_${evento.name}.png',
  };

  /// O pedaço da imagem que aparece, em pixels da arte.
  /// Onde começam o rosto e o peito do monstro, que olha para a esquerda.
  static Offset _rosto(Monstro monstro) => switch (monstro) {
    Monstro.minotauro => const Offset(28, 4),
    Monstro.arauto => const Offset(22, 8),
    Monstro.cavaleiro => const Offset(30, 4),
    Monstro.ferreiro => const Offset(28, 8),
    Monstro.barqueiro => const Offset(32, 10),
    Monstro.olho => const Offset(32, 18),
    Monstro.espantalho => const Offset(36, 10),
    Monstro.lodo => const Offset(26, 34),
    Monstro.coruja => const Offset(36, 14),
    Monstro.grimorio => const Offset(24, 14),
    Monstro.javali => const Offset(14, 40),
    Monstro.mariposa => const Offset(28, 14),
    // O focinho do lobo fica bem à frente do corpo.
    Monstro.lobo => Offset(8, max(0, 90 - monstro.altura)),
    // As velas da coroa sobem bem acima do rosto.
    Monstro.necromante => Offset(32, 98 - monstro.altura),
    // A coroa também, e a cabeça da aranha fica bem abaixo do novelo.
    Monstro.rei => Offset(32, max(0, 90 - monstro.altura) + 10),
    Monstro.aranha => Offset(32, max(0, 90 - monstro.altura) + 27),
    _ => Offset(32, max(0, 90 - monstro.altura)),
  };

  Rect get _recorte => switch (widget.porta) {
    PortaDeMonstro(monstro: Monstro.carcereiro) => const Rect.fromLTWH(
      50,
      31,
      92,
      42,
    ),
    PortaDeMonstro(monstro: Monstro.condenado) => const Rect.fromLTWH(
      42,
      31,
      92,
      42,
    ),
    PortaDeMonstro(:final monstro) => _rosto(monstro) & const Size(56, 42),
    PortaDaFogueira() => const Rect.fromLTWH(-8, 13, 56, 42),
    PortaDeEvento(evento: Evento.mercador) => const Rect.fromLTWH(0, 9, 56, 42),
    PortaDeEvento() => const Rect.fromLTWH(0, 5, 56, 42),
  };

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void didUpdateWidget(_Vao antes) {
    super.didUpdateWidget(antes);
    if (antes.porta != widget.porta) _carregar();
  }

  Future<void> _carregar() async {
    final arquivo = _arquivo;
    final imagem = await Flame.images.load(arquivo);
    if (mounted && arquivo == _arquivo) setState(() => _imagem = imagem);
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, _Vao.altura),
    painter: _PintorDoVao(_imagem, _recorte, switch (widget.porta) {
      PortaDeMonstro(:final porte) => coresDoPorte(porte),
      _ => null,
    }),
  );
}

class _PintorDoVao extends CustomPainter {
  const _PintorDoVao(this.imagem, this.recorte, this.cores);

  final ui.Image? imagem;
  final Rect recorte;
  final List<double>? cores;

  @override
  void paint(Canvas canvas, Size size) {
    const p = umPixel;
    final linhas = size.height ~/ p;
    final meio = (size.width / 2 / p).floor();
    // A porta do chefe é a única da sala, e larga.
    final largo = min(meio - 1, recorte.width > 56 ? 46 : 25);
    Path arco(int raio, int topo) {
      final forma = Path();
      for (var y = topo; y < linhas; y++) {
        // Um arco achatado, para sobrar altura para a figura.
        final alto = min(raio * .62, 16);
        final falta = alto - (y - topo) - .5;
        final m = falta <= 0
            ? raio
            : (raio * sqrt(max(0, 1 - pow(falta / alto, 2)))).round();
        forma.addRect(
          Rect.fromLTRB((meio - m) * p, y * p, (meio + m) * p, (y + 1) * p),
        );
      }
      return forma;
    }

    final tinta = Paint()..isAntiAlias = false;
    canvas
      ..drawPath(arco(largo, 0), tinta..color = const Color(0xFF565180))
      ..drawPath(arco(largo - 1, 1), tinta..color = const Color(0xFF3F3B60))
      ..drawPath(arco(largo - 3, 3), tinta..color = Cores.contorno);
    final imagem = this.imagem;
    if (imagem == null) return;
    canvas
      ..save()
      ..clipPath(arco(largo - 4, 4), doAntiAlias: false)
      ..drawImageRect(
        imagem,
        recorte,
        Rect.fromLTWH(
          meio * p - recorte.width * p / 2,
          size.height - recorte.height * p,
          recorte.width * p,
          recorte.height * p,
        ),
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false
          ..colorFilter = cores == null ? null : ColorFilter.matrix(cores!),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PintorDoVao a) =>
      a.imagem != imagem || a.recorte != recorte || a.cores != cores;
}

/// As três portas da sala e a volta para casa.
class PainelDasPortas extends StatelessWidget {
  const PainelDasPortas({
    super.key,
    required this.expedicao,
    required this.escolhida,
    required this.aoEscolher,
    required this.aoEntrar,
    required this.aoSair,
  });

  static const altura = 376.0;

  final Expedicao expedicao;

  /// De 0 a 2, ou nulo antes do primeiro toque.
  final int? escolhida;
  final ValueChanged<int> aoEscolher;
  final VoidCallback aoEntrar;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    final e = expedicao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Cabecalho.recado(
          e.noFim
              ? 'Falta só o Carcereiro.'
              : e.noChefe
              ? 'Só há um caminho.'
              : 'Por qual porta você vai?',
          forte: true,
          temVolta: false,
          aoVoltar: null,
        ),
        LetraIgual(
          // Nenhuma palavra pode quebrar no meio.
          textos: [for (final p in e.portas) ..._nome(p).split(' ')],
          estilo: Letras.texto.copyWith(height: 1, color: Cores.osso),
          colunas: e.portas.length,
          ocupado: 5 * umPixel,
          construir: (letra) => Row(
            spacing: 2 * umPixel,
            children: [
              for (final (i, porta) in e.portas.indexed)
                Expanded(
                  child: _LadrilhoDaPorta(
                    porta: porta,
                    letra: letra,
                    marcada: i == escolhida,
                    aoTocar: () => aoEscolher(i),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Cabe(
            _Detalhe(
              expedicao: e,
              porta: escolhida == null ? null : e.portas[escolhida!],
            ),
            alinhamento: Alignment.centerLeft,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 10,
          children: [
            Expanded(
              flex: 5,
              child: Botao(
                rotulo: e.nadaFeito ? 'Voltar' : 'Ir para casa',
                aoTocar: aoSair,
              ),
            ),
            Expanded(
              flex: 4,
              child: Botao(
                rotulo: 'Entrar',
                principal: true,
                aoTocar: escolhida == null ? null : aoEntrar,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// O nome curto, que cabe embaixo da porta.
String _nome(Porta porta) => switch (porta) {
  PortaDeMonstro(:final monstro) => monstro.nome,
  PortaDaFogueira() => 'Fogueira',
  PortaDeEvento(:final evento) => evento.nome,
};

class _LadrilhoDaPorta extends StatelessWidget {
  const _LadrilhoDaPorta({
    required this.porta,
    required this.letra,
    required this.marcada,
    required this.aoTocar,
  });

  final Porta porta;
  final TextStyle letra;
  final bool marcada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final nome = _nome(porta);
    final (linha, cor) = switch (porta) {
      PortaDeMonstro(:final risco) => (risco.nome, corDoRisco(risco)),
      PortaDaFogueira() => ('Descanso', Cores.bom),
      PortaDeEvento() => ('Encontro', Cores.inteligencia),
    };
    final completo = switch (porta) {
      final PortaDeMonstro p when p.contra < 0 =>
        '${p.nome}, resiste à sua arma',
      final PortaDeMonstro p when p.contra > 0 =>
        '${p.nome}, sua arma é boa contra ele',
      final PortaDeMonstro p => p.nome,
      _ => nome,
    };
    return Ladrilho(
      rotulo: '$completo, $linha',
      marcado: marcada,
      exclusivo: true,
      halo: 50,
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
      aoTocar: aoTocar,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              _Vao(porta),
              // A mesma gema que marca a raridade na loja.
              if (porta case PortaDeMonstro(:final porte)
                  when porte != Porte.comum)
                Positioned(
                  top: -6,
                  child: Icone(Desenhos.gema, cor: corDoPorte(porte), pixel: 3),
                ),
              if (porta case PortaDeMonstro(:final contra) when contra != 0)
                Positioned(right: 0, bottom: 2, child: _Selo(contra)),
            ],
          ),
          SizedBox(
            height: 42,
            child: Center(
              child: Text(
                nome,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: letra,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              linha,
              style: Letras.texto.copyWith(height: 1, color: cor),
            ),
          ),
        ],
      ),
    );
  }
}

/// O que a arma do herói faz com o monstro da porta: um escudo, se ele resiste
/// a ela, ou um alvo, se é fraco.
class _Selo extends StatelessWidget {
  const _Selo(this.contra);

  final int contra;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2 * umPixel),
    decoration: const ShapeDecoration(
      shape: BordaPixel(),
      color: Color(0xF01D1830),
    ),
    child: Icone(
      contra < 0 ? Desenhos.escudo : Desenhos.alvo,
      cor: contra < 0 ? Cores.perigo : Cores.bom,
    ),
  );
}

/// O que se sabe da porta tocada.
class _Detalhe extends StatelessWidget {
  const _Detalhe({required this.expedicao, required this.porta});

  final Expedicao expedicao;
  final Porta? porta;

  @override
  Widget build(BuildContext context) {
    final cura = expedicao.bencaos.contains(Bencao.brasa)
        ? 'a vida toda'
        : '${Expedicao.curaDaFogueira}% da vida';
    return switch (porta) {
      null => Text(
        expedicao.sala == 1
            ? 'Toque em uma porta para ver o que há atrás dela.'
            : 'Indo para casa agora, você fica com tudo o que achou.',
        style: Letras.texto,
      ),
      PortaDaFogueira() => Text(
        expedicao.vida == expedicao.vidaMaxima
            ? 'Sua vida já está cheia. Aqui não há moedas nem bênção.'
            : 'Cura $cura. Aqui não há moedas nem bênção.',
        style: Letras.texto,
      ),
      PortaDeEvento(:final evento) => Text(
        evento.descricao,
        style: Letras.texto,
      ),
      final PortaDeMonstro p => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (p.porte != Porte.comum)
                Text(switch ((p.porte, p.monstro.feminino)) {
                  (Porte.raro, true) => 'Rara',
                  (Porte.raro, false) => 'Raro',
                  _ =>
                    expedicao.noFim
                        ? 'Chefe da última sala'
                        : 'Chefe da quinta sala',
                }, style: Letras.texto.copyWith(color: corDoPorte(p.porte))),
              if (p.porte != Porte.chefe) Text(_jeito(p), style: Letras.texto),
              Moedas(p.premio),
              if (expedicao.noFim) const Chaves(1),
            ],
          ),
          Text(
            p.risco.grau == 3
                ? 'Seu herói provavelmente cairia nesta luta.'
                : 'Costuma tirar uns ${max(5, (p.risco.perda / 5).round() * 5)}% '
                      'da vida${p.risco.grau == 2 ? ', e dá para cair' : ''}.',
            style: Letras.texto,
          ),
          if (p.monstro.resiste case final tipo?)
            Text.rich(
              TextSpan(
                children: [
                  if (p.contra < 0) ...[
                    TextSpan(text: 'Resiste a ${tipo.nome}: '),
                    TextSpan(
                      text: 'você tira ${-p.contra}% menos.',
                      style: const TextStyle(color: Cores.perigo),
                    ),
                  ] else ...[
                    TextSpan(text: 'Fraqueza: ${tipo.outro.nome}. '),
                    TextSpan(
                      text: 'Você tira ${p.contra}% mais.',
                      style: const TextStyle(color: Cores.bom),
                    ),
                  ],
                ],
              ),
              style: Letras.texto,
            ),
          if (p.monstro.pesado case final golpe?)
            Text(
              'A cada ${golpe.cada} golpes, um é muito mais forte.',
              style: Letras.texto,
            ),
        ],
      ),
    };
  }

  /// O traço que mais marca o monstro.
  static String _jeito(PortaDeMonstro p) {
    final m = p.monstro;
    return switch (m) {
      _ when m.vida >= 120 => 'Aguenta muito',
      _ when m.velocidade >= 115 => 'Ataca rápido',
      _ when m.ataque >= 115 => 'Bate forte',
      _ => 'Sem truques',
    };
  }
}

/// Uma linha que se toca: a bênção ou a oferta de um encontro.
class Opcao extends StatelessWidget {
  const Opcao({
    super.key,
    required this.nome,
    required this.efeito,
    required this.desenho,
    required this.cor,
    required this.aoTocar,
    this.lado,
  });

  Opcao.bencao(Bencao b, {super.key, required this.aoTocar})
    : nome = b.nome,
      efeito = b.efeito,
      desenho = desenhoDaBencao(b),
      cor = corDaBencao(b),
      lado = null;

  static const altura = 66.0;

  final String nome;
  final String efeito;
  final List<String> desenho;
  final Color cor;

  /// O preço, à direita.
  final Widget? lado;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: '$nome. $efeito',
    aoTocar: aoTocar,
    construir: (apertado) => SizedBox(
      height: altura,
      child: Tecla(
        face: aoTocar == null
            ? const Color(0xFF251F3A)
            : const Color(0xFF332D49),
        luz: Cores.borda,
        sombra: Cores.contorno,
        apertado: apertado,
        ligada: aoTocar != null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              SizedBox(
                width: 26,
                child: Center(
                  child: Icone(
                    desenho,
                    cor: aoTocar == null ? Cores.apagado : cor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nome,
                        style: Letras.nome.copyWith(
                          height: 1,
                          color: aoTocar == null ? Cores.apagado : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(efeito, style: Letras.texto.copyWith(height: 1)),
                    ],
                  ),
                ),
              ),
              if (lado case final lado?) ...[const SizedBox(width: 10), lado],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Uma frase e, embaixo, o que dá para fazer: as bênçãos e os encontros.
class PainelDeOpcoes extends StatelessWidget {
  const PainelDeOpcoes({
    super.key,
    required this.titulo,
    required this.texto,
    required this.opcoes,
    this.botao,
  });

  static double altura(int opcoes, {required bool comBotao}) =>
      26 +
      Cabecalho.altura +
      48 +
      opcoes * (Opcao.altura + 8) +
      (comBotao ? Botao.altura + 4 : 0) +
      14;

  final String titulo;
  final Widget texto;
  final List<Opcao> opcoes;
  final Botao? botao;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Cabecalho.recado(titulo, forte: true, temVolta: false, aoVoltar: null),
      Expanded(child: Cabe(texto, alinhamento: Alignment.topLeft)),
      for (final o in opcoes) ...[o, const SizedBox(height: 8)],
      if (botao case final botao?) ...[const SizedBox(height: 4), botao],
      const SizedBox(height: 14),
    ],
  );
}

/// Encolhe o conteúdo se, em telas estreitas, ele passar da altura que tem.
class Cabe extends StatelessWidget {
  const Cabe(this.child, {super.key, this.alinhamento = Alignment.center});

  final Widget child;
  final Alignment alinhamento;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, espaco) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alinhamento,
      child: SizedBox(width: espaco.maxWidth, child: child),
    ),
  );
}

/// A sala, as moedas achadas e a vida, no alto da tela.
class BarraDaExpedicao extends StatelessWidget {
  const BarraDaExpedicao({
    super.key,
    required this.sala,
    required this.profundidade,
    required this.moedas,
    required this.vida,
    required this.vidaMaxima,
    required this.som,
    required this.aoTocarSom,
  });

  /// Sem contar a margem do alto do celular.
  static const altura = 88.0;

  /// Zero antes de entrar.
  final int sala;
  final int profundidade;
  final int moedas;
  final int vida;
  final int vidaMaxima;
  final bool som;
  final VoidCallback aoTocarSom;

  @override
  Widget build(BuildContext context) => Moldura(
    noTopo: true,
    padding: EdgeInsets.fromLTRB(
      20,
      MediaQuery.paddingOf(context).top + 2,
      20,
      8,
    ),
    child: Column(
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  sala == 0
                      ? 'Profundidade $profundidade'
                      : 'Sala $sala de ${Expedicao.salas}',
                  style: Letras.nome.copyWith(height: 1),
                ),
              ),
              if (sala > 0) Moedas(moedas, tamanho: Letras.nome.fontSize),
              const SizedBox(width: 6),
              Apertavel(
                rotulo: som ? 'Desligar o som' : 'Ligar o som',
                aoTocar: aoTocarSom,
                construir: (_) => SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: Icone(
                      som ? Desenhos.som : Desenhos.semSom,
                      cor: som ? Cores.osso : Cores.apagado,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Semantics(
          label: 'Vida: $vida de $vidaMaxima',
          excludeSemantics: true,
          child: Row(
            children: [
              const Icone(Desenhos.coracao, cor: Cores.estamina),
              const SizedBox(width: 10),
              Expanded(
                child: Medidor(fracao: vida / vidaMaxima, cor: Cores.estamina),
              ),
              const SizedBox(width: 10),
              Text(
                '$vida/$vidaMaxima',
                style: Letras.texto.copyWith(height: 1, color: Cores.osso),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// As bênçãos desta expedição, embaixo da barra. Tocar mostra o que cada uma
/// faz.
class FileiraDeBencaos extends StatelessWidget {
  const FileiraDeBencaos({super.key, required this.expedicao});

  final Expedicao expedicao;

  Future<void> _abrir(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => Janela(
      titulo: 'Suas bênçãos',
      conteudo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          for (final b in expedicao.bencaos)
            Row(
              children: [
                SizedBox(
                  width: 26,
                  child: Center(
                    child: Icone(desenhoDaBencao(b), cor: corDaBencao(b)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.nome, style: Letras.nome),
                      Text(
                        expedicao.gasta(b) ? 'Já foi usada' : b.efeito,
                        style: Letras.texto,
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      botoes: [
        Botao(
          rotulo: 'Fechar',
          principal: true,
          aoTocar: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Apertavel(
    rotulo: 'Suas bênçãos: ${expedicao.bencaos.map((b) => b.nome).join(', ')}',
    aoTocar: () => _abrir(context),
    construir: (_) => Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const ShapeDecoration(
        shape: BordaPixel(),
        color: Color(0xE61D1830),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // Mesmo com muitas, elas cabem em uma tela estreita.
        spacing: expedicao.bencaos.length > 7 ? 6 : 10,
        children: [
          for (final b in expedicao.bencaos)
            Icone(
              desenhoDaBencao(b),
              cor: expedicao.gasta(b) ? Cores.borda : corDaBencao(b),
            ),
        ],
      ),
    ),
  );
}
