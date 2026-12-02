import 'api_client.dart';
import '../models/apuesta.dart';

class ApuestaService {
  final ApiClient client;
  ApuestaService(this.client);

  Future<Apuesta> crear({
    required int jornadaId,
    required int grupoId,
    required int usuarioElige8Id,
  }) async {
    final data = await client.post('/apuestas', body: {
      'jornada_id': jornadaId,
      'grupo_id': grupoId,
      'usuario_elige8_id': usuarioElige8Id,
    });
    return Apuesta.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Apuesta>> listarEnCola(int grupoId) async {
    final data = await client.get('/apuestas/grupo/$grupoId/en-cola');
    return (data as List<dynamic>).map((e) => Apuesta.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Apuesta>> listarHistorial(
    int grupoId, {
    String? estadoJornada,
    int skip = 0,
    int? limit,
  }) async {
    final data = await client.get(
      '/apuestas/grupo/$grupoId/historial',
      query: {
        if (estadoJornada != null) 'estado_jornada': estadoJornada,
        if (skip != 0) 'skip': skip,
        if (limit != null) 'limit': limit,
      },
    );
    return (data as List<dynamic>).map((e) => Apuesta.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Apuesta>> listarEnCurso(int grupoId) async {
    final data = await client.get('/apuestas/grupo/$grupoId/en-curso');
    return (data as List<dynamic>).map((e) => Apuesta.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Apuesta>> listarFinalizadas(int grupoId, {int skip = 0, int limit = 10}) async {
    final data = await client.get(
      '/apuestas/grupo/$grupoId/finalizadas',
      query: {'skip': skip, 'limit': limit},
    );
    return (data as List<dynamic>).map((e) => Apuesta.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Apuesta> obtener(int apuestaId) async {
    final data = await client.get('/apuestas/$apuestaId');
    return Apuesta.fromJson(data as Map<String, dynamic>);
  }

  Future<ApuestaDetalle> obtenerDetalle(int apuestaId) async {
    final data = await client.get('/apuestas/$apuestaId/detalle');
    return ApuestaDetalle.fromJson(data as Map<String, dynamic>);
  }

  Future<List<RankingFila>> ranking(int apuestaId) async {
    final data = await client.get('/apuestas/$apuestaId/ranking');
    return (data as List<dynamic>).map((e) => RankingFila.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Apuesta> recalcular(int apuestaId) async {
    final data = await client.post('/apuestas/$apuestaId/recalcular');
    return Apuesta.fromJson(data as Map<String, dynamic>);
  }

  Future<Apuesta> cerrar(int apuestaId) async {
    final data = await client.post('/apuestas/$apuestaId/cerrar');
    return Apuesta.fromJson(data as Map<String, dynamic>);
  }

  Future<Apuesta> cambiarUsuarioElige8(int apuestaId, int usuarioId) async {
    final data = await client.patch(
      '/apuestas/$apuestaId/usuario-elige8',
      body: {'usuario_elige8_id': usuarioId},
    );
    return Apuesta.fromJson(data as Map<String, dynamic>);
  }

  Future<void> eliminar(int apuestaId) async {
    await client.delete('/apuestas/$apuestaId');
  }
}
