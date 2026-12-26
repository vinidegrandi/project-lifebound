import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

import 'som.dart';

Som criarSom() => _SomWeb();

/// Usa um só AudioContext, porque o iPhone libera o som por contexto: depois
/// do primeiro toque na tela, até os sons tocados por conta própria saem.
class _SomWeb implements Som {
  final _contexto = web.AudioContext();
  late final _saida = _contexto.createGain()..connect(_contexto.destination);
  final _arquivos = <String, Future<web.AudioBuffer?>>{};
  final _prontos = <String, web.AudioBuffer>{};
  final _tocando = <(web.AudioBufferSourceNode, web.GainNode)>[];
  Trilha? _trilha;
  bool _ligado = true;

  /// O navegador está liberando o som, depois de um toque.
  Future<void>? _acordando;

  @override
  void preparar() {
    final acordar = ((web.Event _) => _ajustar()).toJS;
    for (final evento in ['pointerup', 'touchend', 'click', 'keydown']) {
      web.document.addEventListener(
        evento,
        acordar,
        web.AddEventListenerOptions(capture: true, passive: true),
      );
    }
    // Com o jogo em segundo plano, a música para.
    web.document.addEventListener('visibilitychange', acordar);
    for (final e in Efeito.values) {
      unawaited(_carregar(e.arquivo));
    }
  }

  void _ajustar() {
    final deveTocar = _ligado && web.document.visibilityState == 'visible';
    if (deveTocar && _contexto.state != 'running') {
      _acordando = _contexto.resume().toDart..ignore();
    } else if (!deveTocar && _contexto.state == 'running') {
      _contexto.suspend().toDart.ignore();
    }
  }

  Future<web.AudioBuffer?> _carregar(String arquivo) =>
      _arquivos[arquivo] ??= () async {
        try {
          final dados = await rootBundle.load(arquivo);
          // decodeAudioData esvazia o que recebe, então vai uma cópia.
          final copia = Uint8List.fromList(Uint8List.sublistView(dados));
          return _prontos[arquivo] = await _contexto
              .decodeAudioData(copia.buffer.toJS)
              .toDart;
        } catch (erro) {
          // Sem o som, o jogo continua.
          debugPrint('Som não carregado: $arquivo ($erro)');
          return null;
        }
      }();

  @override
  void tocar(Efeito efeito, {double volume = 1, double velocidade = 1}) {
    if (_contexto.state == 'running') {
      return _soltar(efeito, volume, velocidade);
    }
    // O toque que libera o som também faz o seu, se não demorar. Fora disso, com
    // o contexto parado, os sons se acumulariam e sairiam todos juntos.
    final pedido = DateTime.now();
    _acordando?.then((_) {
      if (DateTime.now().difference(pedido).inMilliseconds < 400) {
        _soltar(efeito, volume, velocidade);
      }
    }).ignore();
  }

  void _soltar(Efeito efeito, double volume, double velocidade) {
    final som = _prontos[efeito.arquivo];
    if (som == null || !_ligado || _contexto.state != 'running') return;
    final ganho = _contexto.createGain()..gain.value = volume;
    ganho.connect(_saida);
    _contexto.createBufferSource()
      ..buffer = som
      ..playbackRate.value = velocidade
      ..connect(ganho)
      ..start();
  }

  @override
  void trilha(Trilha trilha) {
    if (_trilha == trilha) return;
    _trilha = trilha;
    final agora = _contexto.currentTime;
    for (final (fonte, ganho) in _tocando) {
      ganho.gain
        ..cancelScheduledValues(agora)
        ..setTargetAtTime(0, agora, .3);
      fonte.stop(agora + 1.6);
    }
    _tocando.clear();
    for (final camada in trilha.camadas) {
      unawaited(_repetir(trilha, camada));
    }
  }

  Future<void> _repetir(Trilha trilha, Camada camada) async {
    final som = await _carregar('assets/sons/${camada.nome}.mp3');
    // A pessoa pode ter mudado de lugar enquanto o arquivo carregava.
    if (som == null || _trilha != trilha) return;
    final agora = _contexto.currentTime;
    final ganho = _contexto.createGain()
      ..gain.setValueAtTime(0, agora)
      ..gain.setTargetAtTime(camada.volume, agora, .5);
    ganho.connect(_saida);
    const inicio = .25;
    final fonte = _contexto.createBufferSource()
      ..buffer = som
      ..loop = true
      ..loopStart = inicio
      ..loopEnd = inicio + camada.miolo
      ..connect(ganho)
      ..start(0, inicio);
    _tocando.add((fonte, ganho));
  }

  @override
  void ligar(bool ligado) {
    _ligado = ligado;
    _ajustar();
  }
}
