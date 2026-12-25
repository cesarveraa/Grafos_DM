import 'package:flutter/material.dart';

const _pasos = [
  ('Pon los nodos', 'Con «Nodo», toca el lienzo. A la izquierda van los orígenes y a la derecha los destinos.'),
  ('Únelos', 'Con «Unir», toca un nodo y después el otro, o arrastra de uno a otro.'),
  ('Resuelve', 'Toca «Resolver», completa los costos, la oferta y la demanda, y calcula.'),
  ('Mira el resultado', 'Los arcos que se usan quedan resaltados con la cantidad y su costo.'),
];

void mostrarAyuda(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Cómo se usa'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, (titulo, texto)) in _pasos.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                      text: '${i + 1}. $titulo\n',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: texto),
                  ])),
                ),
              const Text(
                'La esquina noroeste da un reparto válido, pero no siempre el más barato: no mira los costos al asignar.',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}
