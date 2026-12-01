import '../../models/incidencia.dart';

/// Incidencias ficticias para mostrar la app mientras usa datos en memoria.
List<Incidencia> datosDeEjemplo(DateTime ahora) {
  var numero = 0;
  Incidencia crear(
    TipoIncidencia tipo,
    Zona zona,
    Gravedad gravedad,
    String lugar,
    String descripcion, {
    required int hace,
    EstadoIncidencia estado = EstadoIncidencia.pendiente,
  }) {
    return Incidencia(
      id: 'ejemplo-${++numero}',
      tipo: tipo,
      zona: zona,
      detalleLugar: lugar,
      gravedad: gravedad,
      descripcion: descripcion,
      estado: estado,
      fechaReporte: ahora.subtract(Duration(days: hace)),
      fechaAtencion: estado == EstadoIncidencia.atendida ? ahora : null,
      reportadoPor: 'ejemplo',
    );
  }

  const agua = TipoIncidencia.fugaAgua;
  const luz = TipoIncidencia.energiaEncendida;
  return [
    crear(
      agua,
      Zona.laboratorios,
      Gravedad.alta,
      'Baño del segundo piso',
      'El caño no cierra y el agua corre sin parar.',
      hace: 3,
    ),
    crear(
      luz,
      Zona.aulas,
      Gravedad.media,
      'Aula 204',
      'Las luces y el proyector quedan encendidos por la noche.',
      hace: 2,
      estado: EstadoIncidencia.enProceso,
    ),
    crear(
      luz,
      Zona.biblioteca,
      Gravedad.baja,
      'Sala de lectura',
      'Lámparas encendidas con la sala vacía.',
      hace: 1,
    ),
    crear(
      agua,
      Zona.areasVerdes,
      Gravedad.media,
      'Aspersor junto a la entrada',
      'La tubería del aspersor está rota y forma un charco.',
      hace: 1,
    ),
    crear(
      agua,
      Zona.comedor,
      Gravedad.baja,
      'Lavadero principal',
      'Goteo constante en la llave del lavadero.',
      hace: 0,
    ),
    crear(
      luz,
      Zona.oficinas,
      Gravedad.baja,
      'Pasadizo del primer piso',
      'Luces del pasadizo encendidas al mediodía.',
      hace: 4,
      estado: EstadoIncidencia.atendida,
    ),
  ];
}
