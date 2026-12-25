import 'package:flutter/material.dart';
import 'package:grafos/drawer/dibujos.dart';
import 'package:grafos/models/ModelArco.dart';
import 'package:grafos/models/ModelGrafo.dart';
import 'package:grafos/tema.dart';
import 'package:grafos/views/ayuda.dart';
import 'package:grafos/views/editar.dart';
import 'package:grafos/views/matriz_view.dart';

enum Herramienta {
  nodo('Nodo', Icons.add_circle_outline, 'Toca el lienzo para agregar un nodo.'),
  unir('Unir', Icons.timeline, 'Toca un nodo y después otro, o arrastra entre los dos.'),
  mover('Mover', Icons.open_with, 'Arrastra un nodo para cambiarlo de lugar.'),
  curvar('Curvar', Icons.gesture, 'Arrastra el círculo de un arco para curvarlo.'),
  editar('Editar', Icons.edit_outlined, 'Toca un nodo o el costo de un arco para cambiarlo.'),
  borrar('Borrar', Icons.delete_outline, 'Toca un nodo o el costo de un arco para borrarlo.'),
  lienzo('Lienzo', Icons.pan_tool_outlined, 'Arrastra para mover el lienzo.');

  final String nombre;
  final IconData icono;
  final String pista;
  const Herramienta(this.nombre, this.icono, this.pista);
}

class Home extends StatefulWidget {
  final bool conEjemplo;
  const Home({super.key, this.conEjemplo = false});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  final List<ModeloNodo> _nodos = [];
  final List<ModeloArco> _arcos = [];

  /// Oferta de cada origen y demanda de cada destino, para no volver a escribirlas.
  final Map<ModeloNodo, int> _cantidades = {};

  var _herramienta = Herramienta.nodo;
  bool _resuelto = false;
  Size _hoja = Size.zero;
  Offset _desplazamiento = Offset.zero;
  ModeloNodo? _inicioArco;
  Offset? _puntaArco;
  ModeloNodo? _nodoArrastrado;
  ModeloArco? _arcoArrastrado;

  late final _avance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  double get _mitad => _hoja.width / 2;
  bool _esOrigen(ModeloNodo n) => n.x < _mitad;

  @override
  void initState() {
    super.initState();
    if (widget.conEjemplo) {
      // El ejemplo se acomoda al tamaño del lienzo, que se conoce tras el primer cuadro.
      WidgetsBinding.instance.addPostFrameCallback((_) => _cargarEjemplo());
    }
  }

  @override
  void dispose() {
    _avance.dispose();
    super.dispose();
  }

  void _cargarEjemplo() {
    ModeloNodo nodo(String nombre, double x, double y, int cantidad) {
      final n = ModeloNodo(_hoja.width * x, _hoja.height * y, nombre);
      _cantidades[n] = cantidad;
      return n;
    }

    setState(() {
      _vaciar();
      final origenes = [nodo('A', .2, .22, 20), nodo('B', .2, .5, 30), nodo('C', .2, .78, 25)];
      final destinos = [nodo('1', .8, .22, 15), nodo('2', .8, .5, 35), nodo('3', .8, .78, 25)];
      const costos = [
        [8, 6, 10],
        [9, 12, 13],
        [14, 9, 16],
      ];
      _nodos.addAll([...origenes, ...destinos]);
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          _arcos.add(ModeloArco(origenes[i], destinos[j], costos[i][j]));
        }
      }
      _herramienta = Herramienta.mover;
    });
  }

  void _vaciar() {
    _nodos.clear();
    _arcos.clear();
    _cantidades.clear();
    _quitarResultado();
    _inicioArco = null;
    _desplazamiento = Offset.zero;
  }

  void _quitarResultado() {
    _resuelto = false;
    for (final a in _arcos) {
      a.cantidad = 0;
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating));
  }

  // Buscar lo que se tocó

  ModeloNodo? _nodoEn(Offset p) {
    for (final n in _nodos.reversed) {
      if ((n.centro - p).distance <= n.radio + 6) return n;
    }
    return null;
  }

  ModeloArco? _arcoEn(Offset p) {
    for (final a in _arcos.reversed) {
      if ((a.lugarEtiqueta - p).distance <= 22) return a;
    }
    for (final a in _arcos.reversed) {
      final medida = a.trazo.computeMetrics().firstOrNull;
      if (medida == null) continue;
      for (double d = 0; d <= medida.length; d += 6) {
        if ((medida.getTangentForOffset(d)!.position - p).distance <= 9) return a;
      }
    }
    return null;
  }

  String _nombreNuevo(bool origen) {
    final usados = _nodos.map((n) => n.nombre).toSet();
    for (int i = 0;; i++) {
      final nombre = origen
          ? String.fromCharCode(65 + i % 26) + (i < 26 ? '' : '${i ~/ 26}')
          : '${i + 1}';
      if (!usados.contains(nombre)) return nombre;
    }
  }

  // Gestos

  void _alTocar(Offset p) {
    final nodo = _nodoEn(p);
    switch (_herramienta) {
      case Herramienta.nodo:
        if (nodo != null) {
          _nodoArrastrado = nodo;
          return;
        }
        setState(() {
          _quitarResultado();
          _nodos.add(ModeloNodo(p.dx, p.dy, _nombreNuevo(p.dx < _mitad)));
        });
      case Herramienta.unir:
        setState(() {
          if (nodo == null) {
            _inicioArco = null;
          } else if (_inicioArco == null || _inicioArco == nodo) {
            _inicioArco = _inicioArco == nodo ? null : nodo;
          } else {
            _unir(_inicioArco!, nodo);
          }
        });
      case Herramienta.mover:
        _nodoArrastrado = nodo;
      case Herramienta.curvar:
        for (final a in _arcos) {
          if ((a.centro - p).distance <= 22) _arcoArrastrado = a;
        }
      case Herramienta.editar:
        _editar(nodo, nodo == null ? _arcoEn(p) : null);
      case Herramienta.borrar:
        final arco = nodo == null ? _arcoEn(p) : null;
        if (nodo == null && arco == null) return;
        setState(() {
          _quitarResultado();
          _arcos.removeWhere((a) => a == arco || a.origen == nodo || a.destino == nodo);
          _nodos.remove(nodo);
          _cantidades.remove(nodo);
        });
      case Herramienta.lienzo:
        break;
    }
  }

  void _alArrastrar(Offset p, Offset delta) {
    setState(() {
      if (_herramienta == Herramienta.lienzo) {
        _desplazamiento += delta;
      } else if (_nodoArrastrado != null) {
        final n = _nodoArrastrado!;
        final antes = _esOrigen(n);
        n.x += delta.dx;
        n.y += delta.dy;
        if (antes != _esOrigen(n)) _quitarResultado();
      } else if (_arcoArrastrado != null) {
        _arcoArrastrado!.curva += delta;
      } else if (_inicioArco != null) {
        _puntaArco = p;
      }
    });
  }

  void _alSoltar() {
    setState(() {
      if (_puntaArco != null && _inicioArco != null) {
        final fin = _nodoEn(_puntaArco!);
        if (fin != null && fin != _inicioArco) {
          _unir(_inicioArco!, fin);
        } else if (fin == null) {
          _inicioArco = null;
        }
      }
      _puntaArco = null;
      _nodoArrastrado = null;
      _arcoArrastrado = null;
    });
  }

  void _unir(ModeloNodo a, ModeloNodo b) {
    _inicioArco = null;
    if (_arcos.any((arco) => arco.une(a, b))) {
      _avisar('${a.nombre} y ${b.nombre} ya están unidos.');
      return;
    }
    _quitarResultado();
    // Entre lados distintos, el arco siempre sale del origen.
    final alReves = !_esOrigen(a) && _esOrigen(b);
    _arcos.add(alReves ? ModeloArco(b, a, 10) : ModeloArco(a, b, 10));
  }

  Future<void> _editar(ModeloNodo? nodo, ModeloArco? arco) async {
    if (nodo != null) {
      await editarNodo(context, nodo, _esOrigen(nodo) ? Tinta.origen : Tinta.destino);
    } else if (arco != null) {
      final costo = await editarCosto(context, arco);
      if (costo == null) return;
      if (costo != arco.costo) _quitarResultado();
      arco.costo = costo;
    }
    if (mounted) setState(() {});
  }

  Future<void> _resolver() async {
    int deArribaAbajo(ModeloNodo a, ModeloNodo b) => a.y.compareTo(b.y);
    final origenes = _nodos.where(_esOrigen).toList()..sort(deArribaAbajo);
    final destinos = _nodos.where((n) => !_esOrigen(n)).toList()..sort(deArribaAbajo);
    if (origenes.isEmpty || destinos.isEmpty) {
      _avisar('Hace falta al menos un nodo a cada lado de la línea.');
      return;
    }

    ModeloArco? entre(ModeloNodo o, ModeloNodo d) =>
        _arcos.where((a) => a.une(o, d)).firstOrNull;

    final resultado = await Navigator.of(context).push(
      MaterialPageRoute<Resultado>(
        builder: (_) => MatrizView(
          origenes: origenes,
          destinos: destinos,
          costos: [
            for (final o in origenes) [for (final d in destinos) entre(o, d)?.costo]
          ],
          oferta: [for (final o in origenes) _cantidades[o]],
          demanda: [for (final d in destinos) _cantidades[d]],
        ),
      ),
    );
    if (resultado == null || !mounted) return;

    setState(() {
      _quitarResultado();
      for (int i = 0; i < origenes.length; i++) {
        _cantidades[origenes[i]] = resultado.oferta[i];
        for (int j = 0; j < destinos.length; j++) {
          _cantidades[destinos[j]] = resultado.demanda[j];
          var arco = entre(origenes[i], destinos[j]);
          if (arco == null) {
            arco = ModeloArco(origenes[i], destinos[j], 0);
            _arcos.add(arco);
          }
          arco
            ..costo = resultado.costos[i][j]
            ..cantidad = resultado.reparto[i][j];
        }
      }
      _resuelto = true;
      _inicioArco = null;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _avance.value = 1;
    } else {
      _avance.forward(from: 0);
    }
  }

  Future<void> _borrarTodo() async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar todo el grafo?'),
        content: const Text('Se pierden los nodos, los arcos y las cantidades.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Tinta.alerta, foregroundColor: Tinta.noche),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );
    if (seguro == true && mounted) setState(_vaciar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Graph-Maker'),
        actions: [
          FilledButton(onPressed: _resolver, child: const Text('Resolver')),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Más opciones',
            onSelected: (accion) => accion(),
            itemBuilder: (_) => [
              PopupMenuItem(value: _cargarEjemplo, child: const Text('Cargar el ejemplo')),
              PopupMenuItem(value: () => mostrarAyuda(context), child: const Text('Cómo se usa')),
              PopupMenuItem(
                value: _borrarTodo,
                enabled: _nodos.isNotEmpty,
                child: const Text('Borrar todo'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _barraDePista(),
          Expanded(child: LayoutBuilder(builder: (context, espacio) {
            _hoja = espacio.biggest;
            return _lienzo();
          })),
        ],
      ),
      bottomNavigationBar: _barraDeHerramientas(),
    );
  }

  Widget _barraDePista() {
    final total = _arcos.fold(0, (suma, a) => suma + a.cantidad * a.costo);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: _resuelto ? Tinta.lima : Tinta.noche,
      child: Row(
        children: [
          Expanded(
            child: Text(
              _resuelto ? 'Costo total: $total' : _herramienta.pista,
              style: TextStyle(
                fontSize: _resuelto ? 18 : 15,
                fontWeight: _resuelto ? FontWeight.w600 : FontWeight.w400,
                color: _resuelto ? Tinta.noche : Tinta.suave,
              ),
            ),
          ),
          if (_resuelto)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Tinta.noche),
              onPressed: () => setState(_quitarResultado),
              child: const Text('Ver todos los arcos'),
            ),
        ],
      ),
    );
  }

  Widget _lienzo() {
    Offset enHoja(Offset p) => p - _desplazamiento;
    return ClipRect(
      child: InteractiveViewer(
        panEnabled: false,
        minScale: 1,
        maxScale: 3,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (d) => _alTocar(enHoja(d.localPosition)),
          onPanUpdate: (d) => _alArrastrar(enHoja(d.localPosition), d.delta),
          onPanEnd: (_) => _alSoltar(),
          onPanCancel: _alSoltar,
          child: CustomPaint(
            size: Size.infinite,
            painter: PintorHoja(_desplazamiento),
            foregroundPainter: PintorGrafo(
              nodos: _nodos,
              arcos: _arcos,
              desplazamiento: _desplazamiento,
              mitad: _mitad,
              resuelto: _resuelto,
              mostrarManijas: _herramienta == Herramienta.curvar,
              inicioArco: _inicioArco,
              puntaArco: _puntaArco,
              avance: _avance,
            ),
            child: Transform.translate(
              offset: Offset(_desplazamiento.dx, 0),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Lado('Orígenes', Tinta.origen)),
                    Expanded(child: _Lado('Destinos', Tinta.destino)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _barraDeHerramientas() {
    return Material(
      color: Tinta.panel,
      child: SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Row(
              children: [
                for (final h in Herramienta.values)
                  Expanded(
                    child: Semantics(
                      selected: h == _herramienta,
                      child: InkWell(
                        onTap: () => setState(() {
                          _herramienta = h;
                          _inicioArco = null;
                        }),
                        child: SizedBox(
                          height: 76,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: h == _herramienta ? Tinta.degradado : null,
                                ),
                                child: Icon(
                                  h.icono,
                                  color: h == _herramienta ? Colors.white : Tinta.suave,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                h.nombre,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: h == _herramienta ? Tinta.texto : Tinta.suave,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Lado extends StatelessWidget {
  final String nombre;
  final Color color;
  const _Lado(this.nombre, this.color);

  @override
  Widget build(BuildContext context) => Text(
        nombre,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color),
      );
}
