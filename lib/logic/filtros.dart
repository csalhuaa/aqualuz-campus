import '../models/incidencia.dart';

/// Criterios de búsqueda del listado. Un criterio en `null` no filtra.
class FiltroIncidencias {
  const FiltroIncidencias({this.zona, this.estado, this.tipo});

  final Zona? zona;
  final EstadoIncidencia? estado;
  final TipoIncidencia? tipo;

  bool get estaVacio => zona == null && estado == null && tipo == null;

  FiltroIncidencias conZona(Zona? valor) =>
      FiltroIncidencias(zona: valor, estado: estado, tipo: tipo);

  FiltroIncidencias conEstado(EstadoIncidencia? valor) =>
      FiltroIncidencias(zona: zona, estado: valor, tipo: tipo);

  FiltroIncidencias conTipo(TipoIncidencia? valor) =>
      FiltroIncidencias(zona: zona, estado: estado, tipo: valor);

  bool coincide(Incidencia incidencia) =>
      (zona == null || incidencia.zona == zona) &&
      (estado == null || incidencia.estado == estado) &&
      (tipo == null || incidencia.tipo == tipo);

  List<Incidencia> aplicar(Iterable<Incidencia> incidencias) =>
      incidencias.where(coincide).toList();
}
