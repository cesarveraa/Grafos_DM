import 'dart:ui';

class ModeloNodo {
  double x, y;
  double radio;
  String nombre;

  /// Sin color propio, el nodo toma el de su lado: origen o destino.
  Color? color;

  /// Con un segundo color, el nodo se pinta en degradado.
  Color? colorFinal;
  double bordeAncho;

  ModeloNodo(this.x, this.y, this.nombre,
      {this.radio = 24, this.color, this.colorFinal, this.bordeAncho = 0});

  Offset get centro => Offset(x, y);
}
