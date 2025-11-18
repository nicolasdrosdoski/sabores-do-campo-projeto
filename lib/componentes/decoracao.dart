import 'package:flutter/material.dart';
import 'package:sabores_do_campo/_comum/minhas_cores.dart';

InputDecoration getAuthenticationInputDecoration(String label){
  return InputDecoration(
    hintText: label,
    fillColor: Colors.white,
    filled: true,
    contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(64),
    ),
      enabledBorder: OutlineInputBorder( borderRadius: BorderRadius.circular(64),
      borderSide: const BorderSide(color: MinhasCores.begeEscuro, width: 2),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(64),
      borderSide: const BorderSide(color: MinhasCores.primary, width: 4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(64),
      borderSide: const BorderSide(color: Colors.red, width: 4),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(64),
      borderSide: const BorderSide(color: Colors.red, width: 4),
    ),
  );
}
// Borda para o Formulario.
InputDecoration getAuthenticationInputDecorationForm(String label){
  return InputDecoration(
    hintText: label,
    fillColor: Colors.white,
    filled: true,
    contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(64),
    ),
  );
}