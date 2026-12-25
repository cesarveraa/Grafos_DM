import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:grafos/drawer/dibujos.dart';
import 'package:grafos/tema.dart';
import 'package:grafos/views/ayuda.dart';
import 'package:grafos/views/home.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _NodoSuelto {
  Offset lugar, velocidad;
  final Color color;
  _NodoSuelto(this.lugar, this.velocidad, this.color);
}

/// Menú con nodos en movimiento. Al tocar la hoja se agrega otro, unido al más cercano.
class _MainMenuState extends State<MainMenu> with SingleTickerProviderStateMixin {
  final _azar = Random();
  final List<_NodoSuelto> _nodos = [];
  final List<(_NodoSuelto, _NodoSuelto)> _uniones = [];
  final _cuadro = ValueNotifier(0);
  late final Ticker _reloj = createTicker(_mover);
  Size _hoja = Size.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hoja = MediaQuery.sizeOf(context);
    if (_nodos.isEmpty) {
      for (int i = 0; i < 7; i++) {
        _agregar(Offset(_azar.nextDouble() * _hoja.width, _azar.nextDouble() * _hoja.height));
      }
    }
    final quieto = MediaQuery.disableAnimationsOf(context);
    if (quieto && _reloj.isActive) _reloj.stop();
    if (!quieto && !_reloj.isActive) _reloj.start();
  }

  @override
  void dispose() {
    _reloj.dispose();
    _cuadro.dispose();
    super.dispose();
  }

  void _agregar(Offset lugar) {
    final nuevo = _NodoSuelto(
      lugar,
      Offset(_azar.nextDouble() - 0.5, _azar.nextDouble() - 0.5),
      _nodos.length.isEven ? Tinta.origen : Tinta.destino,
    );
    if (_nodos.isNotEmpty) {
      final cercano = _nodos.reduce((a, b) =>
          (a.lugar - lugar).distance < (b.lugar - lugar).distance ? a : b);
      _uniones.add((cercano, nuevo));
    }
    _nodos.add(nuevo);
    _cuadro.value++;
  }

  void _mover(Duration _) {
    for (final n in _nodos) {
      final p = n.lugar + n.velocidad;
      if (p.dx <= 0 || p.dx >= _hoja.width) n.velocidad = n.velocidad.scale(-1, 1);
      if (p.dy <= 0 || p.dy >= _hoja.height) n.velocidad = n.velocidad.scale(1, -1);
      n.lugar = Offset(p.dx.clamp(0, _hoja.width), p.dy.clamp(0, _hoja.height));
    }
    _cuadro.value++;
  }

  void _abrir({bool ejemplo = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => Home(conEjemplo: ejemplo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final angosto = _hoja.width < 600;
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _agregar(d.localPosition),
        child: CustomPaint(
          painter: const PintorHoja(),
          child: CustomPaint(
            painter: _PintorMenu(_nodos, _uniones, _cuadro),
            child: SafeArea(
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: angosto ? 24 : 88, vertical: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Graph-\nMaker',
                        style: TextStyle(
                          fontSize: angosto ? 72 : 120,
                          height: 0.9,
                          letterSpacing: -3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: const Text(
                          'Dibuja un grafo y resuelve el problema de transporte sobre él, con el método de la esquina noroeste.',
                          style: TextStyle(fontSize: 18, height: 1.45),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton(onPressed: _abrir, child: const Text('Dibujar un grafo')),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Tinta.resaltador,
                              foregroundColor: Tinta.texto,
                            ),
                            onPressed: () => _abrir(ejemplo: true),
                            child: const Text('Abrir un ejemplo'),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                            onPressed: () => mostrarAyuda(context),
                            child: const Text('Cómo se usa'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorMenu extends CustomPainter {
  final List<_NodoSuelto> nodos;
  final List<(_NodoSuelto, _NodoSuelto)> uniones;

  _PintorMenu(this.nodos, this.uniones, Listenable cuadro) : super(repaint: cuadro);

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Paint()
      ..color = Tinta.suave.withAlpha(90)
      ..strokeWidth = 2;
    for (final (a, b) in uniones) {
      canvas.drawLine(a.lugar, b.lugar, linea);
    }
    for (final n in nodos) {
      canvas.drawCircle(n.lugar, 18, Paint()..color = Tinta.papel);
      canvas.drawCircle(n.lugar, 18, Paint()..color = n.color.withAlpha(150));
    }
  }

  @override
  bool shouldRepaint(_PintorMenu anterior) => true;
}
