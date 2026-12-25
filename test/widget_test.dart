import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grafos/models/ModelArco.dart';
import 'package:grafos/models/ModelGrafo.dart';
import 'package:grafos/views/matriz_view.dart';

void main() {
  testWidgets('esquina noroeste: reparte y calcula el costo', (tester) async {
    ModeloNodo nodo(String nombre) => ModeloNodo(0, 0, 20, Colors.teal, nombre);

    await tester.pumpWidget(MaterialApp(
      home: MatrizView(
        nodosDemanda: [nodo('A'), nodo('B')],
        nodosOferta: [nodo('C'), nodo('D')],
        matriz: const [
          [2, 3],
          [4, 1],
        ],
      ),
    ));

    final campos = find.byType(TextField);
    for (final (i, cantidad) in ['20', '30', '25', '25'].indexed) {
      await tester.enterText(campos.at(i), cantidad);
    }
    await tester.tap(find.byIcon(Icons.calculate));
    await tester.pump();

    // A-C 20, B-C 5, B-D 25: 20*2 + 5*4 + 25*1
    expect(find.text('Costo Total de Asignación: 85'), findsOneWidget);
  });
}
