import 'package:flutter/material.dart';

/// Colores de una hoja cuadriculada: tinta, dos lapiceros y un resaltador.
abstract final class Tinta {
  static const papel = Color(0xFFF8FBFD);
  static const cuadricula = Color(0xFFDCE8F1);
  static const texto = Color(0xFF17264A);
  static const suave = Color(0xFF52627F);
  static const origen = Color(0xFF1D62B0);
  static const destino = Color(0xFFC13B2A);
  static const resaltador = Color(0xFFFFE04A);
}

final tema = ThemeData(
  fontFamily: 'Archivo',
  scaffoldBackgroundColor: Tinta.papel,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Tinta.origen,
    primary: Tinta.texto,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: Tinta.texto,
    error: Tinta.destino,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    foregroundColor: Tinta.texto,
    titleTextStyle: TextStyle(
      fontFamily: 'Archivo',
      fontSize: 20,
      fontWeight: FontWeight.w800,
      color: Tinta.texto,
    ),
    shape: Border(bottom: BorderSide(color: Tinta.cuadricula)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: const TextStyle(
        fontFamily: 'Archivo',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
);
