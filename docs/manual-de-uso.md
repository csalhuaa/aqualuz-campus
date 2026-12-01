# Manual de uso

Las capturas usan datos de ejemplo.

## Navegación

La app tiene dos secciones, **Incidencias** y **Resumen**. En pantalla estrecha se cambian con la barra inferior y se reporta con el botón flotante **Reportar**. En pantalla amplia (840 píxeles o más) se cambian con la barra lateral y **Reportar** está en la barra superior.

## 1. Reportar una incidencia

No requiere cuenta. Cuando no hay registros, la app lo indica y señala cómo empezar.

<img src="img/01-lista-vacia.png" alt="Lista vacía" width="260"> <img src="img/02-formulario.png" alt="Formulario vacío" width="260">

1. Pulsar **Reportar**.
2. Opcional: **Tomar foto** o **Elegir imagen**.
3. Indicar tipo, zona, detalle del lugar, gravedad y descripción.
4. Pulsar **Registrar**.

La barra inferior tiene un tramo por cada dato obligatorio y escribe cuáles faltan. Si se envía incompleto, cada campo muestra su mensaje y la pantalla se desplaza hasta el primero pendiente.

<img src="img/03-formulario-errores.png" alt="Errores de validación" width="260"> <img src="img/04-formulario-completo.png" alt="Formulario completo" width="260"> <img src="img/05-registro-creado.png" alt="Registro creado" width="260">

### Mensajes de validación

| Campo | Condición | Mensaje |
|---|---|---|
| Tipo | Sin elegir | Selecciona el tipo |
| Zona | Sin elegir | Selecciona la zona |
| Gravedad | Sin elegir | Selecciona la gravedad |
| Detalle del lugar | Vacío | Ingresa el detalle del lugar |
| Detalle del lugar | Menos de 3 caracteres | Escribe al menos 3 caracteres |
| Descripción | Vacía | Ingresa la descripción |
| Descripción | Menos de 10 caracteres | Escribe al menos 10 caracteres |
| Foto | Más de 700 KB | La foto es demasiado pesada. Elige otra |

Los espacios al inicio y al final no cuentan. Los campos de texto no permiten superar su máximo. Si se intenta salir con datos sin guardar, la app pide confirmación.

### Cámara

**Tomar foto** abre la cámara dentro de la app: se dispara y luego se elige **Repetir** o **Usar foto**. Si el equipo tiene varias cámaras, hay un botón para cambiar. La primera vez, el sistema o el navegador piden permiso; si se niega, la app lo explica y permite reintentar. La foto solo se adjunta al reportar.

## 2. Consultar y filtrar

Cada ficha muestra el tipo por color (**azul: agua; amarillo: luz**), los días de espera, la zona, la gravedad, el estado y un icono si tiene foto. Las atendidas aparecen en gris.

Orden: primero las no atendidas, de mayor a menor puntaje; a igual puntaje, la más reciente.

Se puede filtrar por **estado**, **zona** y **tipo**, y combinar los tres. **Limpiar** quita los filtros. Si nada coincide, se indica y se ofrece quitarlos.

<img src="img/12-listado.png" alt="Listado" width="260"> <img src="img/13-listado-filtrado.png" alt="Listado filtrado" width="260">

## 3. Ver el detalle

Al tocar una ficha se ven la descripción, la foto (se amplía al tocarla), el avance, la gravedad, las fechas y los puntos de prioridad. Sin permiso de responsable, solo se consulta.

<img src="img/07-detalle-sin-permiso.png" alt="Detalle sin permiso" width="260">

## 4. Atender (responsable)

1. Pulsar **Responsable** en la barra superior, o **Entrar como responsable** en el detalle.
2. Ingresar correo y contraseña.
3. En el detalle, pulsar **Empezar atención** o **Marcar como atendida**. También se puede tocar cualquiera de los tres pasos del estado.
4. Si fue un error, pulsar **Deshacer**.
5. **Editar datos** permite corregir tipo, zona, detalle, gravedad y descripción.
6. **Salir** vuelve al modo sin cuenta.

<img src="img/08-acceso.png" alt="Acceso" width="260"> <img src="img/09-detalle-responsable.png" alt="Detalle del responsable" width="260"> <img src="img/10-atendida-con-deshacer.png" alt="Incidencia atendida" width="260">

Al marcar como atendida se registra la fecha de atención. Si se reabre, esa fecha se borra.

## 5. Resumen

Indica qué zona atender primero. En el **mapa de prioridad**, cada zona con incidencias sin atender ocupa un espacio proporcional a su puntaje; la primera va en rojo. Para que todas se lean, las zonas pequeñas tienen un tamaño mínimo. Al tocar una zona se abre el listado filtrado.

Debajo están los totales por estado.

<img src="img/06-resumen-con-pendiente.png" alt="Resumen con una pendiente" width="260"> <img src="img/11-resumen-atendida.png" alt="Resumen sin pendientes" width="260"> <img src="img/14-resumen.png" alt="Resumen con varias zonas" width="260">

## 6. Pantalla amplia

![Lista y detalle](img/15-amplia-lista-detalle.png)

![Resumen amplio](img/16-amplia-resumen.png)

![Formulario en dos columnas](img/17-amplia-formulario.png)

## 7. Conexión y errores

| Situación | Qué hace la app |
|---|---|
| Sin conexión, con datos guardados | Avisa y muestra la copia local |
| Cambios hechos sin conexión | Avisa que hay cambios por sincronizar y los envía al reconectar |
| No se pueden cargar los datos | Muestra el mensaje y el botón **Reintentar** |
| El servidor rechaza un cambio | Muestra «No se pudo guardar el cambio» |
| No se puede cargar una foto | Ofrece reintentar |
| Error al iniciar sesión | Explica la causa (datos incorrectos, sin conexión, demasiados intentos) |

La primera apertura necesita conexión para crear la sesión.

<img src="img/18-aviso-sin-conexion.png" alt="Aviso sin conexión" width="260"> <img src="img/19-error-de-carga.png" alt="Error de carga" width="260">
