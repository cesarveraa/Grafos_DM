import 'package:flutter/material.dart';

/// Noche violeta con nodos que brillan, como el menú de la primera versión.
abstract final class Tinta {
  static const noche = Color(0xFF110B2B);
  static const panel = Color(0xFF221950);
  static const puntos = Color(0xFF3A2F70);
  static const texto = Color(0xFFF4F0FF);
  static const suave = Color(0xFFBAB0E4);
  static const origen = Color(0xFFB98AFF);
  static const destino = Color(0xFF35DCC8);
  static const lima = Color(0xFFC8FF4A);
  static const alerta = Color(0xFFFF9DB0);
  static const boton = Color(0xFF7440EE);

  /// Del violeta al azul, para los botones redondos.
  static const degradado = RadialGradient(
    center: Alignment(-0.4, -0.5),
    radius: 1.1,
    colors: [Color(0xFF9A4DFF), Color(0xFF3B49E8)],
  );
}

final tema = ThemeData(
  fontFamily: 'Archivo',
  scaffoldBackgroundColor: Tinta.noche,
  colorScheme: ColorScheme.fromSeed(
    brightness: Brightness.dark,
    seedColor: Tinta.boton,
    primary: Tinta.origen,
    onPrimary: Tinta.noche,
    surface: Tinta.panel,
    surfaceContainer: Tinta.panel,
    surfaceContainerHigh: Tinta.panel,
    onSurface: Tinta.texto,
    error: Tinta.alerta,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Tinta.noche,
    surfaceTintColor: Colors.transparent,
    foregroundColor: Tinta.texto,
    titleTextStyle: TextStyle(
      fontFamily: 'Archivo',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Tinta.texto,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: Tinta.boton,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontFamily: 'Archivo',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
);
