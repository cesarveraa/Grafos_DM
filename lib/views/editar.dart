import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grafos/models/ModelArco.dart';
import 'package:grafos/models/ModelGrafo.dart';
import 'package:grafos/tema.dart';

const _colores = [
  Tinta.origen,
  Tinta.destino,
  Color(0xFF1E7F5C),
  Color(0xFFD9791A),
  Color(0xFF7A3FA8),
  Color(0xFFF2B705),
  Color(0xFF5A6474),
];

Future<void> editarNodo(BuildContext context, ModeloNodo nodo, Color colorDelLado) {
  return showDialog<void>(
    context: context,
    builder: (_) => _DialogoNodo(nodo, colorDelLado),
  );
}

/// Devuelve el costo nuevo, o null si se cancela.
Future<int?> editarCosto(BuildContext context, ModeloArco arco) {
  return showDialog<int>(context: context, builder: (_) => _DialogoCosto(arco));
}

class _DialogoCosto extends StatefulWidget {
  final ModeloArco arco;
  const _DialogoCosto(this.arco);

  @override
  State<_DialogoCosto> createState() => _DialogoCostoState();
}

class _DialogoCostoState extends State<_DialogoCosto> {
  late final _texto = TextEditingController(text: '${widget.arco.costo}');

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _guardar() => Navigator.of(context).pop(int.tryParse(_texto.text));

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('De ${widget.arco.origen.nombre} a ${widget.arco.destino.nombre}'),
      content: TextField(
        controller: _texto,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        decoration: const InputDecoration(labelText: 'Costo por unidad'),
        onSubmitted: (_) => _guardar(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}

class _DialogoNodo extends StatefulWidget {
  final ModeloNodo nodo;
  final Color colorDelLado;
  const _DialogoNodo(this.nodo, this.colorDelLado);

  @override
  State<_DialogoNodo> createState() => _DialogoNodoState();
}

class _DialogoNodoState extends State<_DialogoNodo> {
  late final _nombre = TextEditingController(text: widget.nodo.nombre);
  late double _radio = widget.nodo.radio;
  late double _borde = widget.nodo.bordeAncho;
  late Color? _color = widget.nodo.color;
  late Color? _colorFinal = widget.nodo.colorFinal;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _guardar() {
    final nombre = _nombre.text.trim();
    widget.nodo
      ..nombre = nombre.isEmpty ? widget.nodo.nombre : nombre
      ..radio = _radio
      ..bordeAncho = _borde
      ..color = _color
      ..colorFinal = _colorFinal;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar nodo'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nombre,
                maxLength: 16,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              Text('Tamaño: ${_radio.round()}'),
              Slider(
                min: 16,
                max: 50,
                value: _radio.clamp(16, 50),
                onChanged: (v) => setState(() => _radio = v),
              ),
              const Text('Borde'),
              const SizedBox(height: 8),
              SegmentedButton<double>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('Sin borde')),
                  ButtonSegment(value: 2, label: Text('Fino')),
                  ButtonSegment(value: 4, label: Text('Grueso')),
                ],
                selected: {_borde},
                onSelectionChanged: (s) => setState(() => _borde = s.first),
              ),
              const SizedBox(height: 16),
              const Text('Color'),
              _muestras(_color ?? widget.colorDelLado, (c) => _color = c),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Degradado'),
                value: _colorFinal != null,
                onChanged: (v) => setState(() => _colorFinal = v ? _colores[3] : null),
              ),
              if (_colorFinal != null) _muestras(_colorFinal!, (c) => _colorFinal = c),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }

  Widget _muestras(Color elegido, ValueChanged<Color> alElegir) {
    return Wrap(
      children: [
        for (final c in _colores)
          IconButton(
            tooltip: 'Elegir color',
            isSelected: c == elegido,
            onPressed: () => setState(() => alElegir(c)),
            icon: Icon(Icons.circle, color: c, size: 30),
            selectedIcon: Icon(Icons.check_circle, color: c, size: 30),
          ),
      ],
    );
  }
}
