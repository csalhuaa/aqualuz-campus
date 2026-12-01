/// Cálculo del indicador: qué zona conviene atender primero.
library;

import '../models/incidencia.dart';

/// Días de calendario transcurridos desde el reporte. Un reporte hecho ayer
/// por la noche ya cuenta como un día.
int diasSinAtender(Incidencia incidencia, DateTime ahora) {
  // Se comparan fechas en UTC para que un cambio de horario no altere la cuenta.
  DateTime soloFecha(DateTime momento) {
    final local = momento.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  final dias = soloFecha(ahora)
      .difference(soloFecha(incidencia.fechaReporte))
      .inDays;
  return dias < 0 ? 0 : dias;
}

/// Peso de la gravedad × (1 + días sin atender). Las atendidas no suman.
int puntaje(Incidencia incidencia, DateTime ahora) {
  if (incidencia.estaAtendida) return 0;
  return incidencia.gravedad.peso * (1 + diasSinAtender(incidencia, ahora));
}

/// Resumen de las incidencias sin atender de una zona.
class ResumenZona {
  const ResumenZona({
    required this.zona,
    required this.pendientes,
    required this.puntaje,
    required this.diasMasAntiguo,
  });

  final Zona zona;

  /// Incidencias sin atender (pendientes o en proceso).
  final int pendientes;
  final int puntaje;
  final int diasMasAntiguo;
}

/// Zonas con incidencias sin atender, de mayor a menor prioridad.
List<ResumenZona> calcularResumen(
  Iterable<Incidencia> incidencias,
  DateTime ahora,
) {
  final porZona = <Zona, List<Incidencia>>{};
  for (final incidencia in incidencias) {
    if (incidencia.estaAtendida) continue;
    porZona.putIfAbsent(incidencia.zona, () => []).add(incidencia);
  }

  final resumen = [
    for (final MapEntry(key: zona, value: lista) in porZona.entries)
      ResumenZona(
        zona: zona,
        pendientes: lista.length,
        puntaje: lista.fold(0, (suma, i) => suma + puntaje(i, ahora)),
        diasMasAntiguo: lista
            .map((i) => diasSinAtender(i, ahora))
            .reduce((a, b) => a > b ? a : b),
      ),
  ];

  // Empates: primero la que tiene más incidencias y luego el orden de la lista.
  resumen.sort((a, b) {
    if (a.puntaje != b.puntaje) return b.puntaje - a.puntaje;
    if (a.pendientes != b.pendientes) return b.pendientes - a.pendientes;
    return a.zona.index - b.zona.index;
  });
  return resumen;
}

/// Cantidad de incidencias en cada estado.
Map<EstadoIncidencia, int> contarPorEstado(Iterable<Incidencia> incidencias) {
  final totales = {for (final estado in EstadoIncidencia.values) estado: 0};
  for (final incidencia in incidencias) {
    totales[incidencia.estado] = totales[incidencia.estado]! + 1;
  }
  return totales;
}
