import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grafos/algorithm/northwest.dart';
import 'package:grafos/models/ModelGrafo.dart';
import 'package:grafos/tema.dart';

typedef Resultado = ({
  List<List<int>> costos,
  List<int> oferta,
  List<int> demanda,
  List<List<int>> reparto,
});

/// Tabla de transporte: costos en el centro, oferta a la derecha y demanda abajo.
class MatrizView extends StatefulWidget {
  final List<ModeloNodo> origenes;
  final List<ModeloNodo> destinos;
  final List<List<int?>> costos;
  final List<int?> oferta;
  final List<int?> demanda;

  const MatrizView({
    super.key,
    required this.origenes,
    required this.destinos,
    required this.costos,
    required this.oferta,
    required this.demanda,
  });

  @override
  State<MatrizView> createState() => _MatrizViewState();
}

class _MatrizViewState extends State<MatrizView> {
  static TextEditingController _campo(int? valor) =>
      TextEditingController(text: valor?.toString() ?? '');

  late final _costos = [
    for (final fila in widget.costos) [for (final c in fila) _campo(c)]
  ];
  late final _oferta = [for (final o in widget.oferta) _campo(o)];
  late final _demanda = [for (final d in widget.demanda) _campo(d)];

  Resultado? _resultado;
  String? _falta;

  @override
  void dispose() {
    for (final c in [..._costos.expand((f) => f), ..._oferta, ..._demanda]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _buscarVacio() {
    for (int i = 0; i < _oferta.length; i++) {
      final origen = widget.origenes[i].nombre;
      for (int j = 0; j < _demanda.length; j++) {
        if (_costos[i][j].text.isEmpty) {
          return 'Falta el costo de $origen a ${widget.destinos[j].nombre}.';
        }
      }
      if (_oferta[i].text.isEmpty) return 'Falta la oferta de $origen.';
    }
    for (int j = 0; j < _demanda.length; j++) {
      if (_demanda[j].text.isEmpty) return 'Falta la demanda de ${widget.destinos[j].nombre}.';
    }
    return null;
  }

  void _calcular() {
    FocusScope.of(context).unfocus();
    final falta = _buscarVacio();
    if (falta != null) {
      setState(() => _falta = falta);
      return;
    }
    int valor(TextEditingController c) => int.parse(c.text);
    final oferta = _oferta.map(valor).toList();
    final demanda = _demanda.map(valor).toList();
    setState(() {
      _falta = null;
      _resultado = (
        costos: [for (final fila in _costos) fila.map(valor).toList()],
        oferta: oferta,
        demanda: demanda,
        reparto: esquinaNoroeste(oferta, demanda),
      );
    });
  }

  void _alCambiar(String _) {
    if (_resultado != null || _falta != null) {
      setState(() => _resultado = _falta = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resultado = _resultado;
    return Scaffold(
      appBar: AppBar(title: const Text('Tabla de transporte')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Escribe el costo por unidad de cada camino, lo que ofrece cada origen y lo que pide cada destino.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _tabla(),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              if (_falta != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _falta!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Tinta.alerta,
                      ),
                    ),
                  ),
                ),
              if (resultado == null)
                FilledButton(onPressed: _calcular, child: const Text('Calcular reparto'))
              else
                ..._resumen(resultado),
            ]),
          ),
        ],
      ),
    );
  }

  List<Widget> _resumen(Resultado r) {
    final cuentas = [
      for (int i = 0; i < r.oferta.length; i++)
        for (int j = 0; j < r.demanda.length; j++)
          if (r.reparto[i][j] > 0) '${r.reparto[i][j]} × ${r.costos[i][j]}'
    ];
    final diferencia = r.oferta.fold(0, (a, b) => a + b) - r.demanda.fold(0, (a, b) => a + b);
    return [
      Text(
        'Costo total: ${costoTotal(r.costos, r.reparto)}',
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: Tinta.lima),
      ),
      const SizedBox(height: 8),
      Text(cuentas.join('  +  '), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
      if (diferencia != 0) ...[
        const SizedBox(height: 8),
        Text(
          diferencia > 0
              ? 'La oferta supera a la demanda: quedan $diferencia sin enviar.'
              : 'La demanda supera a la oferta: faltan ${-diferencia} por cubrir.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600, color: Tinta.alerta),
        ),
      ],
      const SizedBox(height: 20),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(r),
        child: const Text('Ver en el grafo'),
      ),
    ];
  }

  Widget _tabla() {
    return Table(
      defaultColumnWidth: const FixedColumnWidth(96),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder.symmetric(
        inside: BorderSide(color: Tinta.noche, width: 4),
      ),
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: Tinta.panel,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          children: [
            const SizedBox(height: 48),
            for (final d in widget.destinos) _titulo(d.nombre, Tinta.destino),
            _titulo('Oferta', Tinta.origen),
          ],
        ),
        for (int i = 0; i < widget.origenes.length; i++)
          TableRow(
            decoration: const BoxDecoration(color: Tinta.panel),
            children: [
              _titulo(widget.origenes[i].nombre, Tinta.origen),
              for (int j = 0; j < widget.destinos.length; j++) _celda(i, j),
              _entrada(
                _oferta[i],
                'Oferta de ${widget.origenes[i].nombre}',
                ValueKey('oferta-$i'),
              ),
            ],
          ),
        TableRow(
          decoration: const BoxDecoration(
            color: Tinta.panel,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          children: [
            _titulo('Demanda', Tinta.destino),
            for (int j = 0; j < widget.destinos.length; j++)
              _entrada(
                _demanda[j],
                'Demanda de ${widget.destinos[j].nombre}',
                ValueKey('demanda-$j'),
              ),
            const SizedBox(height: 72),
          ],
        ),
      ],
    );
  }

  Widget _titulo(String texto, Color color) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color),
        ),
      );

  /// Costo editable y, una vez resuelto, la cantidad resaltada debajo.
  Widget _celda(int i, int j) {
    final cantidad = _resultado?.reparto[i][j] ?? 0;
    return Container(
      height: 72,
      color: cantidad > 0 ? Tinta.lima : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (cantidad > 0)
            Text(
              '$cantidad',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Tinta.noche),
            ),
          Flexible(
            child: _entrada(
              _costos[i][j],
              'Costo de ${widget.origenes[i].nombre} a ${widget.destinos[j].nombre}',
              ValueKey('costo-$i-$j'),
              color: cantidad > 0 ? Tinta.noche : Tinta.texto,
            ),
          ),
        ],
      ),
    );
  }

  Widget _entrada(
    TextEditingController campo,
    String etiqueta,
    Key clave, {
    Color color = Tinta.texto,
  }) {
    return Semantics(
      label: etiqueta,
      child: TextField(
        key: clave,
        controller: campo,
        onChanged: _alCambiar,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        style: TextStyle(fontSize: 17, color: color),
        decoration: const InputDecoration(
          hintText: '—',
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          border: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Tinta.origen, width: 2),
          ),
        ),
      ),
    );
  }
}
