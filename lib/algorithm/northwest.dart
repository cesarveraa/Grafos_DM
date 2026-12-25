import 'dart:math';

/// Reparte la oferta entre las demandas con el método de la esquina noroeste.
///
/// Empieza en la primera fila y columna, asigna todo lo que puede y avanza a la
/// siguiente fila o columna cuando una se agota. No mira los costos.
List<List<int>> esquinaNoroeste(List<int> oferta, List<int> demanda) {
  final queda = [...oferta];
  final falta = [...demanda];
  final reparto = List.generate(oferta.length, (_) => List.filled(demanda.length, 0));

  int i = 0, j = 0;
  while (i < queda.length && j < falta.length) {
    final cantidad = min(queda[i], falta[j]);
    reparto[i][j] = cantidad;
    queda[i] -= cantidad;
    falta[j] -= cantidad;
    final filaLista = queda[i] == 0;
    if (falta[j] == 0) j++;
    if (filaLista) i++;
  }
  return reparto;
}

int costoTotal(List<List<int>> costos, List<List<int>> reparto) {
  int total = 0;
  for (int i = 0; i < reparto.length; i++) {
    for (int j = 0; j < reparto[i].length; j++) {
      total += costos[i][j] * reparto[i][j];
    }
  }
  return total;
}
