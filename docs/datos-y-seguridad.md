# Datos y seguridad

## Dónde se guarda

Proyecto de Firebase `aqualuz-campus`, con Cloud Firestore en la región `southamerica-west1` (Santiago). Android y web leen y escriben la misma base.

## Colecciones

### `incidencias/{id}`

| Campo | Tipo | Nota |
|---|---|---|
| `tipo` | texto | `fugaAgua`, `energiaEncendida` |
| `zona` | texto | `aulas`, `laboratorios`, `biblioteca`, `comedor`, `serviciosHigienicos`, `areasVerdes`, `oficinas` |
| `detalleLugar` | texto | 3 a 80 caracteres |
| `gravedad` | texto | `baja`, `media`, `alta` |
| `descripcion` | texto | 10 a 300 caracteres |
| `estado` | texto | `pendiente`, `enProceso`, `atendida` |
| `fechaReporte` | fecha y hora | No cambia |
| `fechaAtencion` | fecha y hora o nulo | Solo en atendidas |
| `reportadoPor` | texto | Identificador de la sesión; no cambia |
| `tieneFoto` | lógico (opcional) | Presente cuando hay foto; no cambia |

### `fotos/{id}`

Usa el mismo identificador que su incidencia. Tiene un solo campo, `datos`, con la imagen en bytes (máximo 700 KB).

### `responsables/{uid}`

Un documento por responsable; su identificador es el UID de la cuenta. Se crea a mano en la consola de Firebase.

## Persistencia y trabajo sin conexión

- Los datos permanecen en el servidor tras cerrar la app o recargar la página.
- Firestore mantiene una copia local, activada también en la web.
- Sin conexión se puede consultar y registrar; los cambios se envían al reconectar.
- El reporte y su foto se guardan en un mismo lote: se guardan ambos o ninguno.

## Sesiones

| Sesión | Cómo se obtiene | Permisos |
|---|---|---|
| Anónima | Automática al abrir la app | Leer y reportar |
| Responsable | Correo, contraseña y documento en `responsables` | Además, modificar |

Al cerrar sesión, la app pasa a una sesión anónima nueva para seguir leyendo. Una cuenta con correo que no esté en `responsables` es rechazada.

## Reglas de seguridad

Se aplican en el servidor (`firestore.rules`), así que no dependen de la interfaz.

| Operación | Quién | Condiciones |
|---|---|---|
| Leer incidencias y fotos | Cualquier sesión | |
| Crear incidencia | Cualquier sesión | A su nombre, en estado pendiente, con campos válidos y sin campos extra; si anuncia foto, debe guardarse a la vez |
| Modificar incidencia | Responsable | Campos válidos; no cambian autor, fecha de reporte ni existencia de foto |
| Borrar incidencia | Nadie | |
| Crear foto | Autor del reporte | Junto con una incidencia nueva y propia; máximo 700 KB |
| Modificar o borrar foto | Nadie | |
| Consultar `responsables` | Cada cuenta, solo su documento | |
| Escribir en `responsables` | Nadie desde la app | |

## Fotos: por qué en Firestore

Firebase Storage requiere activar un plan de pago. Como las fotos se reducen antes de guardarse, caben en documentos de Firestore dentro del plan gratuito (1 GiB de almacenamiento). La imagen elegida de los archivos se reduce a un máximo de 1024 píxeles; la cámara captura en resolución alta predefinida. En ambos casos se rechaza si supera 700 KB.

## Claves en el código

`lib/firebase_options.dart` y `android/app/google-services.json` contienen identificadores del proyecto que toda app cliente de Firebase incluye. La protección de los datos depende de la autenticación y las reglas. **Ninguna contraseña real debe guardarse en el repositorio.**

## Limitaciones de seguridad

- Cualquiera puede reportar, por lo que son posibles reportes falsos o repetidos; no hay límite de envíos ni App Check.
- La app no permite borrar; un registro erróneo se elimina desde la consola de Firebase (junto con su foto, si tiene).
- Todas las sesiones ven todos los reportes y fotos. Conviene evitar fotografiar personas.
