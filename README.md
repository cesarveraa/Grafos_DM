# Graph-Maker

Dibuja un grafo y resuelve sobre él un problema de transporte con el método de la esquina noroeste. Está hecho en Flutter y funciona en el navegador y en el celular.

**[Probarlo en línea](https://cesarveraa.github.io/Grafos_DM/)** (con «Abrir un ejemplo» ves todo el recorrido)

![Grafo resuelto, con los arcos usados resaltados y el costo total](docs/resultado.png)

## Qué hace

- **Dibujar:** agrega nodos y únelos tocando o arrastrando. Los de la izquierda son orígenes y los de la derecha, destinos.
- **Acomodar:** mueve los nodos, curva los arcos y cambia nombre, tamaño, borde y color.
- **Resolver:** la tabla de transporte ya trae los costos del grafo. Se completan la oferta y la demanda, y calcula el reparto y el costo total.
- **Ver el resultado:** al volver al grafo, los arcos que se usan quedan resaltados con la cantidad y su costo.

| Tabla de transporte | Inicio | En el celular |
| :---: | :---: | :---: |
| ![Tabla resuelta](docs/tabla.png) | ![Pantalla de inicio](docs/inicio.png) | <img src="docs/celular.png" alt="Grafo en el celular" width="200"> |

## Correrlo

```bash
flutter pub get
flutter run -d chrome   # o un celular conectado
flutter test
```

Se probó en Chrome, en tamaño de escritorio y de celular, con Flutter 3.44.

## Límites

- La esquina noroeste da un reparto válido, pero no siempre el más barato: no mira los costos al asignar.
- Si la oferta y la demanda no suman lo mismo, reparte lo que alcanza y avisa la diferencia.
- El grafo no se guarda al cerrar la app.

## Código

| Archivo | Contenido |
| --- | --- |
| `lib/algorithm/northwest.dart` | Reparto y costo total |
| `lib/views/home.dart` | Lienzo y herramientas |
| `lib/views/matriz_view.dart` | Tabla de transporte |
| `lib/views/editar.dart` | Edición de nodos y costos |
| `lib/drawer/dibujos.dart` | Dibujo de la hoja, los nodos y los arcos |
| `lib/tema.dart` | Colores y tipografía |

## Historia

Nació en noviembre de 2024 como trabajo de la universidad. En 2026 se agregó un diseño nuevo, los costos editables en la tabla, el ejemplo y las pruebas.

La tipografía es [Archivo](https://github.com/Omnibus-Type/Archivo), con licencia OFL ([texto](fuentes/OFL.txt)).

## Contacto

Cesar Vera: [LinkedIn](https://www.linkedin.com/in/cesar-mateo-vera) o [cesar.vera.andrade@gmail.com](mailto:cesar.vera.andrade@gmail.com).
