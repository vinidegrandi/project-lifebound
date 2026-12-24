import 'package:material_ui/material_ui.dart';

import 'avatar.dart';
import 'ficha.dart';
import 'progresso.dart';
import 'som.dart';
import 'visual.dart';

/// Distribui os pontos livres. Nada é gasto antes de confirmar.
class PainelAtributos extends StatefulWidget {
  const PainelAtributos({
    super.key,
    required this.progresso,
    required this.avatar,
    required this.aoConfirmar,
    required this.aoVoltar,
  });

  static const altura = 410.0;

  final Progresso progresso;

  /// De onde saem o bônus da classe e o equipamento.
  final Avatar avatar;
  final ValueChanged<Map<Atributo, int>> aoConfirmar;
  final VoidCallback aoVoltar;

  @override
  State<PainelAtributos> createState() => _PainelAtributosState();
}

class _PainelAtributosState extends State<PainelAtributos> {
  final _rascunho = {for (final a in Atributo.values) a: 0};

  int get _gastos => _rascunho.values.fold(0, (soma, n) => soma + n);

  void _mudar(Atributo a, int quanto) {
    Som.jogo.tocar(Efeito.toque, volume: .4, velocidade: quanto > 0 ? 1.2 : .9);
    setState(() => _rascunho[a] = _rascunho[a]! + quanto);
  }

  @override
  Widget build(BuildContext context) {
    final restam = widget.progresso.pontosLivres - _gastos;
    final ficha = Ficha.de(widget.progresso, widget.avatar, mais: _rascunho);
    return Column(
      children: [
        SizedBox(
          height: 34,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Atributos',
                style: TextStyle(fontSize: 28, height: 1, color: Cores.osso),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  maxLines: 1,
                  switch (restam) {
                    0 when _gastos == 0 => 'Suba de nível para ganhar pontos',
                    1 => '1 ponto livre',
                    _ => '$restam pontos livres',
                  },
                  style: TextStyle(
                    fontSize: 21,
                    height: 1,
                    color: restam > 0 ? Cores.ouroClaro : Cores.texto,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final a in Atributo.values)
          Expanded(
            child: _Linha(
              atributo: a,
              ficha: ficha,
              mudou: _rascunho[a]! > 0,
              aoTirar: _rascunho[a]! > 0 ? () => _mudar(a, -1) : null,
              aoPor: restam > 0 ? () => _mudar(a, 1) : null,
            ),
          ),
        SizedBox(
          height: 26,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'As porcentagens são o bônus de '
              '${widget.avatar.classe.nome.toLowerCase()}.',
              style: const TextStyle(fontSize: 18, color: Cores.texto),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Botao(rotulo: 'Voltar', aoTocar: widget.aoVoltar),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Botao(
                rotulo: 'Confirmar',
                principal: true,
                aoTocar: _gastos > 0
                    ? () => widget.aoConfirmar(_rascunho)
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.atributo,
    required this.ficha,
    required this.mudou,
    required this.aoTirar,
    required this.aoPor,
  });

  final Atributo atributo;
  final Ficha ficha;
  final bool mudou;
  final VoidCallback? aoTirar;
  final VoidCallback? aoPor;

  @override
  Widget build(BuildContext context) {
    final classe = ficha.classe!;
    final daDano = atributo == classe.atributoDoDano;
    final dano = [(classe.usaMagia ? 'Magia' : 'Dano', '${ficha.dano}')];
    final (nome, desenho, efeitos) = switch (atributo) {
      Atributo.forca => (
        'Força',
        Desenhos.halter,
        daDano ? dano : const [('Não muda a magia', '')],
      ),
      Atributo.destreza => (
        'Destreza',
        Desenhos.pena,
        [('Velocidade', '${ficha.velocidade}%')],
      ),
      Atributo.inteligencia => (
        'Inteligência',
        Desenhos.livro,
        [if (daDano) ...dano, ('Crítico', '${ficha.critico}%')],
      ),
      Atributo.estamina => (
        'Estamina',
        Desenhos.coracao,
        [('Vida', '${ficha.vida}')],
      ),
    };
    final bonus = classe.bonus[atributo] ?? 0;
    return Row(
      children: [
        SizedBox(
          width: 38,
          child: Center(child: Icone(desenho, cor: Cores.de(atributo))),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Cabe(
                Text(
                  nome,
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1,
                    color: Cores.osso,
                  ),
                ),
              ),
              _Cabe(
                Text.rich(
                  TextSpan(
                    children: [
                      for (final (i, (efeito, quanto)) in efeitos.indexed) ...[
                        TextSpan(text: '${i > 0 ? '  ' : ''}$efeito '),
                        TextSpan(
                          text: quanto,
                          style: const TextStyle(color: Cores.osso),
                        ),
                      ],
                    ],
                  ),
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.1,
                    color: Cores.texto,
                  ),
                ),
              ),
            ],
          ),
        ),
        _Passo('Tirar ponto de $nome', Desenhos.menos, aoTirar),
        SizedBox(
          width: 46,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Cabe(
                Text(
                  '${ficha.pontos[atributo]}',
                  style: TextStyle(
                    fontSize: 30,
                    height: 1,
                    color: mudou ? Cores.ouroClaro : Cores.osso,
                  ),
                ),
              ),
              if (bonus != 0)
                _Cabe(
                  Text(
                    '${comSinal(bonus)}%',
                    style: TextStyle(
                      fontSize: 20,
                      height: 1,
                      color: bonus > 0 ? Cores.bom : Cores.perigo,
                    ),
                  ),
                ),
            ],
          ),
        ),
        _Passo('Pôr ponto em $nome', Desenhos.mais, aoPor),
      ],
    );
  }
}

/// Encolhe o texto nas telas estreitas, em vez de cortar.
class _Cabe extends StatelessWidget {
  const _Cabe(this.texto);

  final Widget texto;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: texto,
  );
}

class _Passo extends StatelessWidget {
  const _Passo(this.rotulo, this.desenho, this.aoTocar);

  final String rotulo;
  final List<String> desenho;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: aoTocar != null,
    label: rotulo,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: aoTocar,
      child: Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        color: aoTocar == null
            ? const Color(0xFF241F38)
            : const Color(0xFF494263),
        child: Icone(
          desenho,
          cor: aoTocar == null ? const Color(0xFF4A4463) : Cores.osso,
        ),
      ),
    ),
  );
}
