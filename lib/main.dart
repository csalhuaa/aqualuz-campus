import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/firebase/firebase_auth_repository.dart';
import 'data/firebase/firestore_incidencia_repository.dart';
import 'data/memoria/auth_repository_memoria.dart';
import 'data/memoria/datos_de_ejemplo.dart';
import 'data/memoria/incidencia_repository_memoria.dart';
import 'firebase_options.dart';

/// Con `--dart-define=DEMO=true` la app usa datos de ejemplo en memoria.
const modoDemo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (modoDemo) {
    runApp(
      AquaLuzApp(
        repositorio: IncidenciaRepositoryMemoria(
          datosDeEjemplo(DateTime.now()),
        ),
        auth: AuthRepositoryMemoria(
          correo: 'responsable@aqualuz.test',
          clave: 'demo1234',
        ),
      ),
    );
    return;
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final firestore = FirebaseFirestore.instance;
  // Copia local para consultar y registrar sin conexión, también en la web.
  firestore.settings = const Settings(persistenceEnabled: true);

  runApp(
    AquaLuzApp(
      repositorio: FirestoreIncidenciaRepository(firestore),
      auth: FirebaseAuthRepository(FirebaseAuth.instance, firestore),
    ),
  );
}
