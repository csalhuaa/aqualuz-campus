import 'package:aqualuz_campus/models/incidencia.dart';

/// Incidencia de ejemplo: cada prueba indica solo lo que le importa.
Incidencia incidencia({
  String id = '1',
  TipoIncidencia tipo = TipoIncidencia.fugaAgua,
  Zona zona = Zona.laboratorios,
  Gravedad gravedad = Gravedad.media,
  EstadoIncidencia estado = EstadoIncidencia.pendiente,
  DateTime? fechaReporte,
}) {
  return Incidencia(
    id: id,
    tipo: tipo,
    zona: zona,
    detalleLugar: 'Baño del segundo piso',
    gravedad: gravedad,
    descripcion: 'El caño no cierra y gotea sin parar',
    estado: estado,
    fechaReporte: fechaReporte ?? DateTime(2026, 11, 30, 9),
    reportadoPor: 'anonimo',
  );
}
