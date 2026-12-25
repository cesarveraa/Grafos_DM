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

const _brillos = [
  Tinta.origen,
  Tinta.destino,
  Color(0xFF5B8CFF),
  Color(0xFFFF6FAE),
  Color(0xFFFFB84D),
];

class _NodoSuelto {
  Offset lugar, velocidad;
  final Color color;
  final double radio;
  _NodoSuelto(this.lugar, this.velocidad, this.color, this.radio);
}

/// Menú con nodos en movimiento. Al tocar el fondo se agrega otro, unido al más cercano.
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
      for (int i = 0; i < (_hoja.width < 600 ? 8 : 14); i++) {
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
      _brillos[_nodos.length % _brillos.length],
      _hoja.width < 600 ? 7 + _azar.nextDouble() * 8 : 12 + _azar.nextDouble() * 18,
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
          painter: _PintorMenu(_nodos, _uniones, _cuadro),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Graph-Maker',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: angosto ? 52 : 92,
                        height: 1,
                        letterSpacing: -1.5,
                        fontWeight: FontWeight.w600,
                        shadows: const [Shadow(color: Tinta.boton, blurRadius: 40)],
                      ),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: const Text(
                        'Dibuja un grafo y resuelve el problema de transporte sobre él, con el método de la esquina noroeste.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.45,
                          shadows: [Shadow(color: Tinta.noche, blurRadius: 6), Shadow(color: Tinta.noche, blurRadius: 6)],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Wrap(
                      spacing: angosto ? 16 : 32,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        _Redondo('Dibujar un grafo', _abrir),
                        _Redondo('Abrir un ejemplo', () => _abrir(ejemplo: true)),
                        _Redondo('Cómo se usa', () => mostrarAyuda(context)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón con forma de nodo.
class _Redondo extends StatelessWidget {
  final String texto;
  final VoidCallback alTocar;
  const _Redondo(this.texto, this.alTocar);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x997440EE), blurRadius: 32)],
      ),
      child: Material(
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          width: 144,
          height: 144,
          decoration: const BoxDecoration(gradient: Tinta.degradado),
          child: InkWell(
            onTap: alTocar,
            child: Center(
              child: SizedBox(
                width: 104,
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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
      ..color = Tinta.suave.withAlpha(60)
      ..strokeWidth = 2;
    for (final (a, b) in uniones) {
      canvas.drawLine(a.lugar, b.lugar, linea);
    }
    for (final n in nodos) {
      pintarBola(canvas, n.lugar, n.radio, n.color);
    }
  }

  @override
  bool shouldRepaint(_PintorMenu anterior) => true;
}
