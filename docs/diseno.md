# Diseño de la interfaz

## Idea

Una **señalética de campus**: bloques de color sólido, cifras grandes y texto muy legible, para entender el estado de un vistazo.

## Color

El color tiene significado fijo: **azul siempre es agua y amarillo siempre es luz**.

| Nombre | Valor | Uso |
|---|---|---|
| Tinta | `#0E2233` | Texto, barras y botones principales |
| Tinta suave | `#4A5D6C` | Texto secundario |
| Agua | `#0B5FA5` | Fugas de agua |
| Luz | `#FFC83D` | Luces y equipos; resaltes |
| Niebla | `#EAF1F4` | Fondo |
| Línea | `#C9D8DF` | Bordes y elementos atenuados |
| Alerta | `#C62F35` | Pendientes, errores y zona prioritaria |
| Resuelto | `#17694B` | Atendidas |

## Tipografía

| Fuente | Uso | Motivo |
|---|---|---|
| Barlow Condensed | Títulos y cifras | Inspirada en rótulos; compacta y visible |
| Atkinson Hyperlegible | Texto | Diseñada para distinguir bien cada carácter |

Ambas tienen licencia OFL y se incluyen en `assets/fonts`, por lo que se ven igual sin conexión.

## Elementos propios

| Elemento | Qué comunica |
|---|---|
| Ficha con bloque de color | Tipo y días de espera sin leer el texto |
| Medidor de gravedad | Tres barras: cuantas más llenas, más grave |
| Recorrido del estado | Los tres pasos y en cuál está la incidencia |
| Mapa de prioridad | El tamaño de cada zona refleja su urgencia |
| Selectores visuales | Todas las opciones a la vista, sin listas desplegables |
| Barra de avance del formulario | Qué datos faltan antes de enviar |

## Adaptación al ancho

| Elemento | Menos de 840 px | 840 px o más |
|---|---|---|
| Navegación | Barra inferior | Barra lateral |
| Listado y detalle | Pantallas separadas | Lista a la izquierda y detalle a la derecha |
| Botón Reportar | Flotante | En la barra superior |
| Formulario | Una columna | Dos columnas |

El límite está definido en `anchoAmplio` (`lib/widgets/comunes.dart`). La cuadrícula de zonas pasa además de 2 a 3 columnas según el espacio disponible.

## Accesibilidad

- El estado y la gravedad se distinguen por icono, forma y texto, no solo por color.
- Los elementos gráficos tienen etiquetas para lectores de pantalla.
- La animación del mapa de prioridad se desactiva si el sistema pide reducir movimiento.
- Los botones usan texto que describe su acción.

No se ha hecho una evaluación formal de accesibilidad ni pruebas con usuarios.
