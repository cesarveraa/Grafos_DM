import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grafos/algorithm/northwest.dart';
import 'package:grafos/main.dart';
import 'package:grafos/models/ModelGrafo.dart';
import 'package:grafos/views/matriz_view.dart';

void main() {
  test('reparte desde la esquina noroeste', () {
    final reparto = esquinaNoroeste([20, 30, 25], [15, 35, 25]);
    expect(reparto, [
      [15, 5, 0],
      [0, 30, 0],
      [0, 0, 25],
    ]);
    expect(costoTotal([[8, 6, 10], [9, 12, 13], [14, 9, 16]], reparto), 910);
  });

  test('con oferta y demanda distintas reparte lo que alcanza', () {
    expect(esquinaNoroeste([10], [4, 3]), [[4, 3]]);
    expect(esquinaNoroeste([5, 0, 2], [10]), [[5], [0], [2]]);
  });

  testWidgets('la tabla avisa lo que falta y calcula el costo', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MatrizView(
        origenes: [ModeloNodo(0, 0, 'A'), ModeloNodo(0, 0, 'B')],
        destinos: [ModeloNodo(0, 0, '1'), ModeloNodo(0, 0, '2')],
        costos: const [[2, 3], [4, null]],
        oferta: const [20, 30],
        demanda: const [25, null],
      ),
    ));

    await tester.tap(find.text('Calcular reparto'));
    await tester.pump();
    expect(find.text('Falta el costo de B a 2.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('costo-1-1')), '1');
    await tester.enterText(find.byKey(const ValueKey('demanda-1')), '25');
    await tester.tap(find.text('Calcular reparto'));
    await tester.pump();
    // A-1 20, B-1 5, B-2 25: 20*2 + 5*4 + 25*1
    expect(find.text('Costo total: 85'), findsOneWidget);
  });

  testWidgets('el ejemplo se resuelve y vuelve al grafo', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Abrir un ejemplo'));
    // El menú se mueve sin parar, así que no sirve pumpAndSettle.
    Future<void> esperar() async {
      for (int i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await esperar();
    await tester.tap(find.text('Resolver'));
    await esperar();
    await tester.tap(find.text('Calcular reparto'));
    await esperar();
    expect(find.text('Costo total: 910'), findsOneWidget);
    await tester.ensureVisible(find.text('Ver en el grafo'));
    await tester.pump();
    await tester.tap(find.text('Ver en el grafo'));
    await esperar();
    expect(find.text('Ver todos los arcos'), findsOneWidget);
  });
}
