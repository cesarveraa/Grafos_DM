# Graph-Maker

App en Flutter para dibujar grafos con el dedo o el mouse y resolver sobre ellos un problema de transporte con el método de la esquina noroeste. La hice en noviembre de 2024 para la universidad.

![A la izquierda, la matriz con el reparto y su costo; a la derecha, el grafo con los arcos elegidos](docs/asignacion.png)

## Qué hace

- **Dibujar:** se agregan, mueven y borran nodos, y se unen con arcos curvos que se pueden deformar.
- **Personalizar:** nombre, tamaño, borde y color (sólido o degradado) de cada nodo, y el peso de cada arco.
- **Resolver:** los nodos de la mitad izquierda de la pantalla son las filas de la matriz y los de la derecha las columnas. Se ingresan las cantidades de cada uno, la app reparte y calcula el costo total.
- **Volver al dibujo:** el grafo queda solo con los arcos que se usan y la cantidad que lleva cada uno.

## Cómo usarla

1. Con **+**, toca la pantalla para crear nodos a cada lado.
2. Con la **flecha**, toca el nodo de la izquierda y después el de la derecha para unirlos. Cada arco empieza con peso 10.
3. Con el **recuadro punteado**, toca un arco para cambiar su peso.
4. Abre la matriz con el ícono de cuadrícula, escribe las cantidades y toca la calculadora.
5. Toca **Volver con Resultados**.

## Correrla

```bash
flutter pub get
flutter run -d chrome   # o un celular conectado
flutter test
```

Se probó en el navegador con Flutter 3.44.

## Límites

- La esquina noroeste da un reparto válido, no necesariamente el más barato: no mira los costos al asignar.
- La suma de cantidades de los dos lados debería ser igual. Si no lo es, lo que sobra queda sin asignar.
- El grafo no se guarda al cerrar la app.

## Código

| Archivo | Contenido |
| --- | --- |
| `lib/views/home.dart` | Lienzo y herramientas de dibujo |
| `lib/views/matriz_view.dart` | Matriz, reparto y costo |
| `lib/views/main_menu.dart` | Menú con nodos en movimiento |
| `lib/drawer/dibujos.dart` | Dibujo de nodos y arcos |

## Contacto

Cesar Vera: [LinkedIn](https://www.linkedin.com/in/cesar-mateo-vera) o [cesar.vera.andrade@gmail.com](mailto:cesar.vera.andrade@gmail.com).
