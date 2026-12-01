# Arquitectura

## Tecnologías

| Herramienta | Versión | Para qué |
|---|---|---|
| Flutter / Dart | 3.47.9 / 3.13.7 | Una sola base de código para Android y web |
| `provider` | ^6.1.5 | Compartir el estado con las pantallas |
| `firebase_core` | ^5.2.0 | Conexión con Firebase |
| `firebase_auth` | ^7.1.0 | Sesión anónima y con correo |
| `cloud_firestore` | ^7.2.0 | Datos en la nube y copia local |
| `camera` | ^0.12.2 | Cámara dentro de la app |
| `image_picker` | ^1.2.4 | Elegir una imagen de los archivos |

## Capas

```mermaid
flowchart TD
    UI["Pantallas y widgets<br/>screens/, widgets/"] --> C["Controlador<br/>IncidenciasController"]
    C --> L["Reglas de la app<br/>validadores, filtros, prioridad"]
    C --> R["Contratos<br/>IncidenciaRepository, AuthRepository"]
    R --> F["Firebase<br/>data/firebase/"]
    R --> M["Memoria<br/>data/memoria/"]
    F --> S[("Cloud Firestore<br/>y Authentication")]
```

- Las **pantallas** muestran datos y avisan acciones; no conocen Firebase.
- El **controlador** (`ChangeNotifier`) guarda el estado y notifica los cambios.
- La **lógica** son funciones sin interfaz, fáciles de probar.
- Los **repositorios** son contratos con dos implementaciones: Firebase (uso real) y memoria (pruebas y demostración). Cambiar de una a otra no toca las pantallas.

## Estructura de carpetas

```
lib/
  main.dart                  Arranque: Firebase o modo demostración
  app.dart                   Proveedores y tema
  firebase_options.dart      Configuración generada de Firebase
  models/incidencia.dart     Entidad y sus valores posibles
  logic/
    validadores.dart         Mensajes de campos inválidos
    filtros.dart             Filtro por estado, zona y tipo
    prioridad.dart           Días de espera, puntaje y totales
    incidencias_controller.dart
  data/
    incidencia_repository.dart   Contrato de datos
    auth_repository.dart         Contrato de sesión
    firebase/                    Implementación real
    memoria/                     Implementación en memoria y ejemplos
  screens/                   inicio, listado, formulario, detalle,
                             resumen, acceso y cámara
  widgets/                   Piezas reutilizables
  theme/tema.dart            Colores y tipografías
test/                        Pruebas automáticas
tool/                        Pruebas de reglas, capturas y evidencias
firestore.rules              Reglas de seguridad
```

## Recorrido de un reporte

```mermaid
sequenceDiagram
    participant P as Formulario
    participant C as Controlador
    participant R as Repositorio
    participant S as Firestore
    P->>P: Valida los campos
    P->>C: crear(datos, foto)
    C->>R: crear(incidencia, foto)
    C-->>P: Responde de inmediato
    R->>S: Lote: incidencia y foto
    S-->>R: Emite los datos actualizados
    R-->>C: Nueva lista
    C-->>P: Se redibujan listado y resumen
```

El cambio de estado sigue el mismo camino, con `cambiarEstado`, y solo si la sesión es de un responsable.

## Decisiones de diseño

| Decisión | Motivo |
|---|---|
| No esperar la confirmación del servidor al guardar | Sin conexión la espera no termina; la copia local actualiza la pantalla y los errores se avisan después |
| Contratos de repositorio | Probar la app sin red y poder cambiar de servicio |
| `provider` con un solo controlador | Suficiente para una entidad y fácil de explicar |
| Zonas, tipos y estados como `enum` | Evitan valores mal escritos y facilitan filtrar |
| La prioridad se calcula, no se guarda | Cambia cada día y así nunca queda desactualizada |
| Fotos en una colección aparte | El listado no descarga imágenes |
| Cámara propia con el paquete `camera` | Mismo comportamiento en Android y web, incluida la cámara de una computadora |
| Documentos dañados se omiten | Un registro incorrecto no oculta los demás |
