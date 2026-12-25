import 'dart:ui';

import 'package:grafos/models/ModelGrafo.dart';

class ModeloArco {
  ModeloNodo origen, destino;
  int costo;

  /// Unidades que lleva en la solución; cero si no se usa.
  int cantidad = 0;

  /// Cuánto se aparta la curva de la línea recta, medido en su centro.
  Offset curva;

  ModeloArco(this.origen, this.destino, this.costo, {this.curva = Offset.zero});

  Offset get centro => (origen.centro + destino.centro) / 2 + curva;

  Path get trazo {
    final control = (origen.centro + destino.centro) / 2 + curva * 2;
    return Path()
      ..moveTo(origen.x, origen.y)
      ..quadraticBezierTo(control.dx, control.dy, destino.x, destino.y);
  }

  /// Punto a un cuarto del camino: ahí las etiquetas de arcos cruzados no se tapan.
  Offset get lugarEtiqueta {
    const t = 0.27;
    final control = (origen.centro + destino.centro) / 2 + curva * 2;
    return origen.centro * ((1 - t) * (1 - t)) +
        control * (2 * t * (1 - t)) +
        destino.centro * (t * t);
  }

  bool une(ModeloNodo a, ModeloNodo b) =>
      (origen == a && destino == b) || (origen == b && destino == a);
}
