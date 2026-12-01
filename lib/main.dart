import 'package:flutter/material.dart';

import 'app.dart';
import 'data/memoria/auth_repository_memoria.dart';
import 'data/memoria/datos_de_ejemplo.dart';
import 'data/memoria/incidencia_repository_memoria.dart';

void main() {
  // Versión temporal con datos en memoria, hasta conectar Firebase.
  runApp(
    AquaLuzApp(
      repositorio: IncidenciaRepositoryMemoria(datosDeEjemplo(DateTime.now())),
      auth: AuthRepositoryMemoria(
        correo: 'responsable@aqualuz.test',
        clave: 'demo1234',
      ),
    ),
  );
}
