import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:grafos/models/ModelArco.dart';
import 'package:grafos/models/ModelGrafo.dart';
import 'package:grafos/tema.dart';

/// Fondo de puntos, que acompaña al lienzo cuando se mueve.
class PintorHoja extends CustomPainter {
  final Offset desplazamiento;
  const PintorHoja([this.desplazamiento = Offset.zero]);

  static const _lado = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    final puntos = [
      for (double x = desplazamiento.dx % _lado; x < size.width; x += _lado)
        for (double y = desplazamiento.dy % _lado; y < size.height; y += _lado) Offset(x, y),
    ];
    canvas.drawPoints(
      PointMode.points,
      puntos,
      Paint()
        ..color = Tinta.puntos
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(PintorHoja anterior) => anterior.desplazamiento != desplazamiento;
}

/// Bola con luz arriba a la izquierda y un halo de su color.
void pintarBola(Canvas canvas, Offset centro, double radio, Color color, {Color? colorFinal}) {
  canvas.drawCircle(
    centro,
    radio * 1.15,
    Paint()
      ..color = color.withAlpha(150)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radio * 0.6),
  );
  canvas.drawCircle(
    centro,
    radio,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.45),
        radius: 1.1,
        colors: [Color.lerp(color, Colors.white, 0.35)!, colorFinal ?? color],
      ).createShader(Rect.fromCircle(center: centro, radius: radio)),
  );
}

class PintorGrafo extends CustomPainter {
  final List<ModeloNodo> nodos;
  final List<ModeloArco> arcos;
  final Offset desplazamiento;

  /// Línea que separa orígenes (izquierda) de destinos (derecha).
  final double mitad;
  final bool resuelto;
  final bool mostrarManijas;
  final ModeloNodo? inicioArco;
  final Offset? puntaArco;
  final Animation<double> avance;

  PintorGrafo({
    required this.nodos,
    required this.arcos,
    required this.desplazamiento,
    required this.mitad,
    required this.resuelto,
    required this.mostrarManijas,
    required this.inicioArco,
    required this.puntaArco,
    required this.avance,
  }) : super(repaint: avance);

  Color _colorDe(ModeloNodo n) =>
      n.color ?? (n.x < mitad ? Tinta.origen : Tinta.destino);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(desplazamiento.dx, desplazamiento.dy);

    final division = Paint()
      ..color = Tinta.suave.withAlpha(110)
      ..strokeWidth = 1.5;
    for (double y = -desplazamiento.dy; y < size.height - desplazamiento.dy; y += 12) {
      canvas.drawLine(Offset(mitad, y), Offset(mitad, y + 6), division);
    }

    for (final arco in arcos) {
      _dibujarArco(canvas, arco);
    }
    if (inicioArco != null && puntaArco != null) {
      canvas.drawLine(
        inicioArco!.centro,
        puntaArco!,
        Paint()
          ..color = Tinta.suave
          ..strokeWidth = 2,
      );
    }
    for (final arco in arcos) {
      _dibujarEtiqueta(canvas, arco);
    }
    for (final nodo in nodos) {
      _dibujarNodo(canvas, nodo);
    }
  }

  void _dibujarArco(Canvas canvas, ModeloArco arco) {
    final usado = resuelto && arco.cantidad > 0;
    final trazo = arco.trazo;
    if (usado) {
      final medida = trazo.computeMetrics().firstOrNull;
      if (medida != null) {
        canvas.drawPath(
          medida.extractPath(0, medida.length * avance.value),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9
            ..strokeCap = StrokeCap.round
            ..color = Tinta.lima.withAlpha(120)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
      }
    }
    canvas.drawPath(
      trazo,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = usado ? 3.5 : 2
        ..color = usado ? Tinta.lima : Tinta.suave.withAlpha(resuelto ? 60 : 190),
    );
    if (mostrarManijas) {
      canvas.drawCircle(arco.centro, 8, Paint()..color = Tinta.panel);
      canvas.drawCircle(
        arco.centro,
        8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Tinta.origen,
      );
    }
  }

  void _dibujarEtiqueta(Canvas canvas, ModeloArco arco) {
    if (resuelto && arco.cantidad == 0) return;
    final texto = _texto(
      resuelto ? '${arco.cantidad} × ${arco.costo}' : '${arco.costo}',
      resuelto ? Tinta.noche : Tinta.texto,
      15,
    );
    final caja = Rect.fromCenter(
      center: arco.lugarEtiqueta,
      width: texto.width + 14,
      height: texto.height + 6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(caja, const Radius.circular(99)),
      Paint()..color = resuelto ? Tinta.lima : Tinta.panel,
    );
    texto.paint(canvas, caja.topLeft + const Offset(7, 3));
  }

  void _dibujarNodo(Canvas canvas, ModeloNodo nodo) {
    final color = _colorDe(nodo);
    if (nodo == inicioArco) {
      canvas.drawCircle(nodo.centro, nodo.radio + 7, Paint()..color = Tinta.lima);
    }
    pintarBola(canvas, nodo.centro, nodo.radio, color, colorFinal: nodo.colorFinal);
    if (nodo.bordeAncho > 0) {
      canvas.drawCircle(
        nodo.centro,
        nodo.radio,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = nodo.bordeAncho
          ..color = Tinta.texto,
      );
    }

    // Si el nombre no entra en el círculo, va debajo.
    final claro = color.computeLuminance() > 0.25;
    var nombre = _texto(nodo.nombre, claro ? Tinta.noche : Colors.white, 16);
    var lugar = nodo.centro - Offset(nombre.width / 2, nombre.height / 2);
    if (nombre.width > nodo.radio * 2 - 8) {
      nombre = _texto(nodo.nombre, Tinta.texto, 14);
      lugar = nodo.centro + Offset(-nombre.width / 2, nodo.radio + 5);
    }
    nombre.paint(canvas, lugar);
  }

  TextPainter _texto(String texto, Color color, double tamano) => TextPainter(
        text: TextSpan(
          text: texto,
          style: TextStyle(
            fontFamily: 'Archivo',
            fontSize: tamano,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  bool shouldRepaint(PintorGrafo anterior) => true;
}
