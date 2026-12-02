import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/apuesta.dart';
import '../../models/temporada_jornada.dart';
import '../../state/auth_provider.dart';
import '../../state/group_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/common.dart';
import 'queue_detail_screen.dart';
import '../../core/theme/app_colors.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _cargando = true;
  bool _cargandoMas = false;
  bool _hayMas = true;
  String? _error;
  final List<Apuesta> _finalizadas = [];
  final Map<int, Jornada> _jornadas = {};
  final Map<int, String> _competicionesPorJornada = {};
  final _fmt = DateFormat('dd/MM/yyyy HH:mm');

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
      _hayMas = true;
      _finalizadas.clear();
      _jornadas.clear();
      _competicionesPorJornada.clear();
    });
    try {
      final auth = context.read<AuthProvider>();
      final groupProvider = context.read<GroupProvider>();
      await _cargarPagina(
        auth: auth,
        grupoId: groupProvider.grupoActual!.id,
      );
      setState(() {});
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _cargando = false);
    }
  }

  Future<void> _cargarPagina({
    required AuthProvider auth,
    required int grupoId,
  }) async {
    final apuestas = await auth.apuestaService.listarHistorial(
      grupoId,
      estadoJornada: 'finalizada',
      skip: _finalizadas.length,
      limit: 10,
    );

    for (final apuesta in apuestas) {
      if (_finalizadas.any((existente) => existente.id == apuesta.id)) continue;
      final jornada = await auth.jornadaService.obtener(apuesta.jornadaId);
      if (jornada.estado != EstadoJornada.finalizada) continue;
      _finalizadas.add(apuesta);
      _jornadas[apuesta.jornadaId] = jornada;
      final competiciones = await auth.partidoService
          .listarCompeticionesPorTemporada(jornada.temporadaId);
      final partidos = await auth.partidoService
          .listarPorJornada(jornada.id);
      final nombres = partidos
          .map((p) => competiciones
              .firstWhere((c) => c.id == p.competicionTemporadaId)
              .competicion!
              .nombre)
          .toSet()
          .toList();
      _competicionesPorJornada[jornada.id] = nombres.join(' · ');
    }

    _hayMas = apuestas.length == 10;
  }

  Future<void> _cargarMas() async {
    if (_cargandoMas || !_hayMas) return;
    setState(() => _cargandoMas = true);
    try {
      final auth = context.read<AuthProvider>();
      final groupProvider = context.read<GroupProvider>();
      await _cargarPagina(
        auth: auth,
        grupoId: groupProvider.grupoActual!.id,
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _cargandoMas = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: RefreshIndicator(
        onRefresh: _cargar,
        child: ListView(
          children: [
            Text('Últimos resultados', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('Historial de quinielas finalizadas.', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            if (_cargando)
              const CargandoWidget()
            else if (_error != null)
              ErrorBanner(mensaje: _error!, onReintentar: _cargar)
            else if (_finalizadas.isEmpty)
              const EstadoVacio(
                icono: Icons.history_outlined,
                titulo: 'Todavía no hay quinielas finalizadas',
              )
            else
              Column(
                children: [
                  for (final apuesta in _finalizadas)
                    Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.emoji_events_outlined),
                        title: Text(_jornadas[apuesta.jornadaId]?.nombre ?? 'Jornada #${apuesta.jornadaId}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if ((_competicionesPorJornada[apuesta.jornadaId] ?? '').isNotEmpty)
                              Text(_competicionesPorJornada[apuesta.jornadaId]!),
                            if (_jornadas[apuesta.jornadaId] != null)
                              Text(
                                _fmt.format(_jornadas[apuesta.jornadaId]!.fechaCierre),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                        trailing: Text(
                          '${((apuesta.beneficio ?? 0) - (apuesta.precio ?? 0)).toStringAsFixed(2)} €',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: ((apuesta.beneficio ?? 0) - (apuesta.precio ?? 0)) > 0
                                ? AppColors.aciertos
                                : AppColors.errores,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => QueueDetailScreen(apuestaId: apuesta.id))),
                      ),
                    ),
                  if (_hayMas)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: OutlinedButton(
                        onPressed: _cargandoMas ? null : _cargarMas,
                        child: _cargandoMas
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Cargar más resultados'),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
