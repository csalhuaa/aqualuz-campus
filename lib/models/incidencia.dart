/// Tipo de desperdicio que se reporta.
enum TipoIncidencia {
  fugaAgua('Fuga de agua'),
  energiaEncendida('Luz o equipo encendido');

  const TipoIncidencia(this.etiqueta);

  final String etiqueta;
}

/// Zonas fijas del campus.
enum Zona {
  aulas('Pabellón de aulas'),
  laboratorios('Laboratorios'),
  biblioteca('Biblioteca'),
  comedor('Comedor'),
  serviciosHigienicos('Servicios higiénicos'),
  areasVerdes('Áreas verdes'),
  oficinas('Oficinas administrativas');

  const Zona(this.etiqueta);

  final String etiqueta;
}

/// Gravedad de la incidencia. El peso se usa para calcular la prioridad.
enum Gravedad {
  baja('Baja', 1),
  media('Media', 2),
  alta('Alta', 3);

  const Gravedad(this.etiqueta, this.peso);

  final String etiqueta;
  final int peso;
}

/// Situación de atención de la incidencia.
enum EstadoIncidencia {
  pendiente('Pendiente'),
  enProceso('En proceso'),
  atendida('Atendida');

  const EstadoIncidencia(this.etiqueta);

  final String etiqueta;
}

/// Registro de una fuga de agua o de un consumo de energía innecesario.
class Incidencia {
  const Incidencia({
    required this.id,
    required this.tipo,
    required this.zona,
    required this.detalleLugar,
    required this.gravedad,
    required this.descripcion,
    required this.fechaReporte,
    required this.reportadoPor,
    this.estado = EstadoIncidencia.pendiente,
    this.fechaAtencion,
    this.tieneFoto = false,
  });

  /// Reconstruye una incidencia a partir de los datos guardados.
  /// El identificador viaja aparte porque es el nombre del documento.
  factory Incidencia.fromMap(String id, Map<String, Object?> datos) {
    return Incidencia(
      id: id,
      tipo: TipoIncidencia.values.byName(datos['tipo'] as String),
      zona: Zona.values.byName(datos['zona'] as String),
      detalleLugar: datos['detalleLugar'] as String,
      gravedad: Gravedad.values.byName(datos['gravedad'] as String),
      descripcion: datos['descripcion'] as String,
      estado: EstadoIncidencia.values.byName(datos['estado'] as String),
      fechaReporte: datos['fechaReporte'] as DateTime,
      fechaAtencion: datos['fechaAtencion'] as DateTime?,
      reportadoPor: datos['reportadoPor'] as String,
      tieneFoto: datos['tieneFoto'] as bool? ?? false,
    );
  }

  final String id;
  final TipoIncidencia tipo;
  final Zona zona;
  final String detalleLugar;
  final Gravedad gravedad;
  final String descripcion;
  final EstadoIncidencia estado;
  final DateTime fechaReporte;
  final DateTime? fechaAtencion;

  /// Identificador de la sesión que registró la incidencia.
  final String reportadoPor;

  /// La foto se guarda aparte y se pide solo al abrir el detalle.
  final bool tieneFoto;

  bool get estaAtendida => estado == EstadoIncidencia.atendida;

  /// Copia con otros datos. El estado se cambia con [conEstado].
  Incidencia copyWith({
    TipoIncidencia? tipo,
    Zona? zona,
    String? detalleLugar,
    Gravedad? gravedad,
    String? descripcion,
  }) {
    return Incidencia(
      id: id,
      tipo: tipo ?? this.tipo,
      zona: zona ?? this.zona,
      detalleLugar: detalleLugar ?? this.detalleLugar,
      gravedad: gravedad ?? this.gravedad,
      descripcion: descripcion ?? this.descripcion,
      estado: estado,
      fechaReporte: fechaReporte,
      fechaAtencion: fechaAtencion,
      reportadoPor: reportadoPor,
      tieneFoto: tieneFoto,
    );
  }

  /// Copia con un nuevo estado. La fecha de atención solo existe mientras la
  /// incidencia está atendida.
  Incidencia conEstado(EstadoIncidencia nuevo, DateTime ahora) {
    return Incidencia(
      id: id,
      tipo: tipo,
      zona: zona,
      detalleLugar: detalleLugar,
      gravedad: gravedad,
      descripcion: descripcion,
      estado: nuevo,
      fechaReporte: fechaReporte,
      fechaAtencion: nuevo == EstadoIncidencia.atendida
          ? fechaAtencion ?? ahora
          : null,
      reportadoPor: reportadoPor,
      tieneFoto: tieneFoto,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'tipo': tipo.name,
      'zona': zona.name,
      'detalleLugar': detalleLugar,
      'gravedad': gravedad.name,
      'descripcion': descripcion,
      'estado': estado.name,
      'fechaReporte': fechaReporte,
      'fechaAtencion': fechaAtencion,
      'reportadoPor': reportadoPor,
      if (tieneFoto) 'tieneFoto': true,
    };
  }
}
