import 'package:flutter/material.dart';

import 'app.dart';
import 'data/memoria/auth_repository_memoria.dart';
import 'data/memoria/incidencia_repository_memoria.dart';

void main() {
  // Versión temporal con datos en memoria, hasta conectar Firebase.
  runApp(
    AquaLuzApp(
      repositorio: IncidenciaRepositoryMemoria(),
      auth: AuthRepositoryMemoria(
        correo: 'responsable@aqualuz.test',
        clave: 'demo1234',
      ),
    ),
  );
}
